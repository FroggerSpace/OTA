# FroggerSpace OTA Repository (`frogger`)

This repository hosts OTA metadata and changelogs for **Nothing Phone (4a) (`frogger`)** running **LineageOS**, consumed by `org.lineageos.updater`.

## Files

- `frogger.json` — OTA feed consumed by `updater_server_url`.
- `changelog_frogger.txt` — Device changelog consumed by `menu_changelog_url`.

## `frogger.json` Schema (`org.lineageos.updater`)

LineageOS Updater expects a top-level JSON array matching `List<NetworkUpdate>`:

```json
[
  {
    "datetime": 1796465000,
    "files": [
      {
        "filename": "lineage-24.0-20261205-UNOFFICIAL-frogger.zip",
        "os_patch_level": "2026-12-05",
        "os_sdk_level": 37,
        "ota_property_files": "payload_metadata.bin:...,payload.bin:...,payload_properties.txt:...",
        "sha256": "<sha256sum>",
        "size": 1788769237,
        "url": "https://github.com/FroggerSpace/OTA/releases/download/<tag>/<filename>"
      }
    ],
    "type": "UNOFFICIAL",
    "version": "24.0"
  }
]
```

Notes:
- `type` must match `ro.lineage.releasetype` (`UNOFFICIAL` for unofficial builds, lowercase/exact depending on build prop; `UpdatesNetworkDataSource` compares against device release type).
- `version` must match `ro.lineage.build.version` (`24.0`).
- `os_patch_level`, `os_sdk_level`, and `ota_property_files` are optional (streaming OTA uses `ota_property_files` from `META-INF/com/android/metadata`).

## Publishing a Release

1. Upload the OTA `.zip` to [GitHub Releases](https://github.com/FroggerSpace/OTA/releases):
   ```bash
   gh release create <tag> <path/to/lineage-*.zip> --repo FroggerSpace/OTA --title "<tag>" --notes-file changelog_frogger.txt
   ```
2. Update `frogger.json` with `ro.build.date.utc` (`datetime`), `sha256sum`, byte `size`, `filename`, `type`, `version`, and the release asset `url`.
3. Update `changelog_frogger.txt`, commit, and push to `main`.
