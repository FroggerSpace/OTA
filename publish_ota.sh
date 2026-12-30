#!/usr/bin/env bash
set -euo pipefail

# Usage: ./publish_ota.sh [rom_root_or_out_dir] [--test] [--yes]
ROM_ARG="/mnt/build/kageviaanrom/smrth/lineage"
TEST_FLAG=0
AUTO_YES=0
for arg in "$@"; do
  case "$arg" in
    --test) TEST_FLAG=1 ;;
    --yes|-y) AUTO_YES=1 ;;
    *) ROM_ARG="$arg" ;;
  esac
done

if [[ "$ROM_ARG" == */out/target/product/* ]]; then
  OUT="$ROM_ARG"
  ROM_ROOT="${ROM_ARG%%/out/target/product/*}"
else
  ROM_ROOT="${ROM_ARG%/}"
  OUT="$ROM_ROOT/out/target/product/frogger"
fi

OTA_REPO="FroggerSpace/Releases"
OTA_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUTHOR_NAME="Samarth"
AUTHOR_EMAIL="smrth097@gmail.com"

ZIP="$(ls -t "$OUT"/lineage-24.0-*-UNOFFICIAL-frogger.zip | head -n 1)"
[[ -f "$ZIP" ]] || { echo "No zip found in $OUT"; exit 1; }
TAG="$(basename "$ZIP" | sed -n 's/.*-\([0-9]\{8\}\)-.*/\1/p')"
DATE_S="${TAG:0:4}-${TAG:4:2}-${TAG:6:2}"

echo ">>> ROM root: $ROM_ROOT"
echo ">>> Build:    $(basename "$ZIP") (tag=$TAG, test=$TEST_FLAG)"

git -C "$OTA_DIR" fetch origin main
git -C "$OTA_DIR" checkout main
git -C "$OTA_DIR" pull --rebase origin main

python3 - "$ZIP" "$OUT" "$ROM_ROOT" "$TAG" "$DATE_S" "$TEST_FLAG" "$OTA_DIR" << 'EOF'
import glob, hashlib, json, os, re, subprocess, sys, urllib.parse, urllib.request, zipfile
import xml.etree.ElementTree as ET

zp, out, rom_root, tag, date_s, is_test, ota_dir = sys.argv[1:8]
is_test = is_test == "1"
fn = os.path.basename(zp)
sha = lambda p: hashlib.file_digest(open(p, "rb"), "sha256").hexdigest()
zsha = sha(zp)
sz = os.path.getsize(zp)

with zipfile.ZipFile(zp) as zf:
    meta = dict(
        l.split("=", 1)
        for l in zf.read("META-INF/com/android/metadata").decode().splitlines()
        if "=" in l
    )

ts = meta["post-timestamp"].strip()
patch = meta["post-security-patch-level"].strip()
sdk = int(meta["post-sdk-level"].strip())
opf = meta["ota-property-files"].strip()

# 1. Update frogger.json
json_path = os.path.join(ota_dir, "frogger.json")
with open(json_path, "w") as f:
    json.dump([{
        "datetime": int(ts),
        "files": [{
            "filename": fn,
            "os_patch_level": patch,
            "os_sdk_level": sdk,
            "ota_property_files": opf,
            "sha256": zsha,
            "size": sz,
            "url": f"https://github.com/FroggerSpace/Releases/releases/download/{tag}/{fn}",
        }],
        "type": "UNOFFICIAL",
        "version": "24.0",
    }], f, indent=2)
    f.write("\n")

# 2. Auto-generate filtered changelog from .repo/local_manifests/*.xml
cl_path = os.path.join(ota_dir, "changelog_frogger.txt")
old_cl = open(cl_path).read() if os.path.exists(cl_path) else ""
m = re.search(r"(\d{4}-\d{2}-\d{2})", old_cl)
prev_date = m.group(1) if m else "2026-12-05"
since_iso = f"{prev_date}T23:59:59Z"

SKIP_RE = re.compile(
    r"(clean up comments|dead code|unused|soong namespace|beautify|typo|fixup|"
    r"reformat|readme|convert .* to kotlin|statusmanager call|"
    r"^(chore|refactor|style|docs|ci):|\[skip changelog\])",
    re.IGNORECASE,
)

def section_name(path):
    mapping = {
        "device/nothing/frogger": "Device Tree",
        "kernel/nothing/sm7635": "Kernel",
        "kernel/nothing/sm7635-modules": "Kernel Modules",
        "kernel/nothing/sm7635-devicetrees": "Kernel Devicetrees",
        "packages/apps/ParanoidGlyph": "Glyph Interface",
        "packages/apps/GlyphAdapter": "Glyph Adapter",
        "vendor/nothing/frogger": "Vendor",
        "hardware/nothing": "Hardware",
    }
    return mapping.get(path, os.path.basename(path))

def get_commits(path, repo_name, revision):
    full = os.path.join(rom_root, path)
    if os.path.isdir(full):
        try:
            shallow = subprocess.check_output(
                ["git", "-C", full, "rev-parse", "--is-shallow-repository"], text=True
            ).strip()
            if shallow != "true":
                res = subprocess.check_output(
                    ["git", "-C", full, "log", f"--after={prev_date}T23:59:59",
                     "--no-merges", "--format=%s"], text=True
                ).strip()
                return [l.strip() for l in res.splitlines() if l.strip()]
        except Exception:
            pass
    if repo_name and revision:
        br = urllib.parse.quote(revision, safe="")
        url = f"https://api.github.com/repos/FroggerSpace/{repo_name}/commits?sha={br}&since={since_iso}&per_page=50"
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "FroggerSpace-OTA"})
            data = json.load(urllib.request.urlopen(req, timeout=15))
            return [c["commit"]["message"].splitlines()[0].strip() for c in data if c.get("commit")]
        except Exception as e:
            print(f">>> Warn: could not fetch {repo_name} ({revision}): {e}")
    return []

sections = []
seen = set()
for mf in sorted(glob.glob(os.path.join(rom_root, ".repo/local_manifests/*.xml"))):
    root = ET.parse(mf).getroot()
    for p in root.findall("project"):
        path = p.attrib.get("path", "")
        if not path or path in seen:
            continue
        seen.add(path)
        name = p.attrib.get("name", "")
        full = os.path.join(rom_root, path)
        rev = p.attrib.get("revision", "")
        if os.path.isdir(full):
            try:
                cur_br = subprocess.check_output(
                    ["git", "-C", full, "branch", "--show-current"], text=True
                ).strip()
                if cur_br:
                    rev = cur_br
            except Exception:
                pass
        commits = [c for c in get_commits(path, name, rev) if not SKIP_RE.search(c)]
        if commits:
            bullets = "\n".join(f"  - {c}" for c in commits)
            sections.append(f"* {section_name(path)}:\n{bullets}")

body = "\n\n".join(sections) if sections else "* Misc:\n  - Synced latest sources and rebuilt"
suffix = " (TEST)" if is_test else ""
entry = (
    f"====================\n"
    f"     {date_s}{suffix}\n"
    f"====================\n"
    f"LineageOS 24.0 UNOFFICIAL - Nothing Phone (4a) (frogger)\n"
    f"Security patch: {patch}\n\n"
    f"{body.rstrip()}\n\n\n"
)

if date_s not in old_cl:
    open(cl_path, "w").write(entry + old_cl)
else:
    print(f">>> {date_s} already in changelog_frogger.txt, skipping duplicate.")

# 3. Release notes
imgs = ["boot.img", "init_boot.img", "recovery.img", "super_empty.img"]
lines = "\n".join(f"- `{i}`: `{sha(os.path.join(out, i))}`" for i in imgs)
prefix = "**TEST BUILD** — " if is_test else ""
open(os.path.expanduser("~/ota_notes.md"), "w").write(
    f"{prefix}LineageOS 24.0 UNOFFICIAL for Nothing Phone (4a) (`frogger`)\n\n"
    f"Build info:\n"
    f"- Version: `24.0-{tag}-UNOFFICIAL-frogger`\n"
    f"- Security patch: `{patch}`\n"
    f"- Build UTC timestamp: `{ts}`\n\n"
    f"Included files & SHA-256:\n"
    f"- `{fn}`: `{zsha}`\n"
    f"{lines}\n"
)
EOF

if [[ "$AUTO_YES" -eq 0 ]]; then
  while true; do
    echo ">>> Generated changelog preview:"
    head -n 35 "$OTA_DIR/changelog_frogger.txt"
    read -r -p ">>> [Enter] publish, [e] edit changelog, [q] abort: " ans
    case "${ans,,}" in
      ""|y|yes) break ;;
      e|edit) "${EDITOR:-nano}" "$OTA_DIR/changelog_frogger.txt" ;;
      q|quit|n|no)
        git -C "$OTA_DIR" checkout -- frogger.json changelog_frogger.txt
        rm -f "$HOME/ota_notes.md"
        echo ">>> Aborted and reverted local changes."
        exit 0
        ;;
      *) echo ">>> Type Enter, e, or q." ;;
    esac
  done
fi

cd "$OTA_DIR"
git add frogger.json changelog_frogger.txt
if ! git diff --cached --quiet; then
  MSG="frogger: Publish $TAG UNOFFICIAL build"
  [[ "$TEST_FLAG" -eq 1 ]] && MSG="frogger: Publish $TAG UNOFFICIAL build [TEST]"
  GIT_COMMITTER_NAME="$AUTHOR_NAME" GIT_COMMITTER_EMAIL="$AUTHOR_EMAIL" \
    git commit --author="$AUTHOR_NAME <$AUTHOR_EMAIL>" -s -m "$MSG"
  git push origin main
fi
git tag -f "$TAG"
git push -f origin "$TAG"

gh release delete "$TAG" -y --repo "$OTA_REPO" 2>/dev/null || true
REL_FLAGS=(--latest --title "LineageOS 24.0 UNOFFICIAL - Nothing Phone (4a) ($TAG)")
[[ "$TEST_FLAG" -eq 1 ]] && REL_FLAGS=(--prerelease --title "LineageOS 24.0 UNOFFICIAL - Nothing Phone (4a) ($TAG) [TEST]")

gh release create "$TAG" "$ZIP" "$OUT/boot.img" "$OUT/init_boot.img" "$OUT/recovery.img" "$OUT/super_empty.img" \
  --repo "$OTA_REPO" "${REL_FLAGS[@]}" --notes-file "$HOME/ota_notes.md"
rm -f "$HOME/ota_notes.md"
echo ">>> Done!"
