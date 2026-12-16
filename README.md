# OTA Repository

OTA metadata and changelogs consumed by `org.lineageos.updater`.

## Files

- `<device>.json` — OTA feed (`updater_server_url`)
- `changelog_<device>.txt` — Changelog (`menu_changelog_url`)

## Feed Fields

- `datetime`: `ro.build.date.utc` (`post-timestamp`)
- `files`: `filename`, `sha256`, `size`, `url` (optional: `os_patch_level`, `os_sdk_level`, `ota_property_files` for streaming A/B OTA)
- `type`: matches `ro.lineage.releasetype`
- `version`: matches `ro.lineage.build.version`

## Publishing a Release

1. Upload the OTA `.zip` to GitHub Releases via `gh release create <tag> <path/to/lineage-*.zip> --repo FroggerSpace/OTA --title "<title>"`.
2. Update `<device>.json` with `datetime`, `sha256`, `size`, `url`, and `ota_property_files`.
3. Update `changelog_<device>.txt`, commit, and push to `main`.
