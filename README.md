# LineageOS Downloads

Unofficial LineageOS 24.0 builds for the **Nothing Phone (4a) (`frogger`)**.

- Latest builds & images: [GitHub Releases](https://github.com/FroggerSpace/releases/releases)
- Changelog: [`changelog_frogger.txt`](changelog_frogger.txt)

## Requirements
- Latest stock Android 16 firmware, an unlocked bootloader, and USB debugging enabled from Developer Options.
- Latest LineageOS `.zip` package plus `boot.img`, `init_boot.img`, `recovery.img`, and `super_empty.img` from [Releases](https://github.com/FroggerSpace/releases/releases).
- Latest version of Google's `platform-tools` and a computer.

## First flash steps
1. Reboot to bootloader:
   ```bash
   adb reboot bootloader
   ```
2. Flash LineageOS images:
   ```bash
   fastboot flash boot boot.img
   fastboot flash init_boot init_boot.img
   fastboot flash recovery recovery.img
   fastboot wipe-super super_empty.img
   ```
3. Reboot to recovery:
   ```bash
   fastboot reboot recovery
   ```
4. Do a factory reset (**Factory Reset → Format data / factory reset**).
5. Sideload the LineageOS `.zip` package (**Apply Update → Apply from ADB**):
   ```bash
   adb sideload lineage-*.zip
   ```
6. Reboot to system.

## Manually updating from recovery
1. Reboot to recovery:
   ```bash
   adb reboot recovery
   ```
2. Sideload the LineageOS `.zip` package (**Apply Update → Apply from ADB**):
   ```bash
   adb sideload lineage-*.zip
   ```
3. Reboot to system.

## Reporting bugs / requesting features
Open an issue in this repo with the exact LineageOS build date and steps to reproduce.

- Issues involving third-party mods, Magisk/KSU, custom kernels, custom recoveries, or Play Integrity will be ignored and closed.
- Only use the exact images provided in the release section when reporting bugs.

## FAQS

### Q1: Are Google Apps included with LineageOS?

Answer: No, these builds are vanilla unless noted otherwise on the release page.

### Q2: Is the build signed and does it pass Play Integrity?

Answer: Yes, builds are signed with release keys. However, they do not pass Play Integrity out of the box.

### Q3: How long can I expect a new release of LineageOS?

Answer: There is no fixed schedule—builds are published in free time when meaningful changes or security patches are ready.

## Disclaimer
Your warranty is void and I am not responsible for bricks, bootloops, or data loss.
