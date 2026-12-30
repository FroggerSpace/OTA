# LineageOS Downloads

## Requirements

- An unlocked bootloader and USB debugging enabled from developer options.
- The latest LineageOS `.zip` package and `boot`, `init_boot`, `recovery` and `super_empty` `.img` files for `frogger` available [here](https://github.com/FroggerSpace/releases/releases).
- The latest version of Google's `platform-tools` and a computer.

## First flash steps

1. Reboot to bootloader:
   ```bash
   adb reboot bootloader
   ```

2. Wipe super (only needed when coming from stock):
   ```bash
   fastboot wipe-super super_empty.img
   ```

3. Flash LineageOS recovery:
   ```bash
   fastboot flash recovery recovery.img
   ```

4. Reboot to recovery:
   ```bash
   fastboot reboot recovery
   ```

5. Do a factory reset (**Factory Reset > Format data / factory reset**).

6. Sideload the LineageOS `.zip` package (**Apply Update -> Apply from ADB**):
   ```bash
   adb sideload lineage-*.zip
   ```
   > **Note (GApps):** If you are flashing a vanilla build and want GApps, reboot to recovery after sideloading the ROM and sideload your GApps package before booting into System.

7. Reboot to System.

## Manually updating from recovery

1. Reboot to recovery:
   ```bash
   adb reboot recovery
   ```

2. Sideload the LineageOS `.zip` package (**Apply Update -> Apply from ADB**):
   ```bash
   adb sideload lineage-*.zip
   ```

3. Reboot to System.

## Reporting bugs / requesting features

Create an issue here with the exact LineageOS version and steps on how to reproduce if it's an issue, or what you want to be added into LineageOS.

Google Apps, Magisk, KSU and SafetyNet/Play Integrity related bugs/requests will be ignored and immediately closed!

Additionally, if you aren't using exactly the same files available in the release section (ex: using a different recovery, a different kernel or being rooted), your issue will be ignored and immediately closed!

## FAQS

### Q1: How do I update my firmware after flashing LineageOS ?

Answer: Firmware is included in the LineageOS .zip package, so there is no need to flash it separately.

### Q2: Are Google Apps included with LineageOS ?

Answer: Only for the GMS builds, the Google Apps in those builds come from MindTheGapps. Non GMS build remains vanilla.

### Q3: Is the LineageOS .zip package signed and passes SafetyNet and Play Integrity ?

Answer: Yes, builds are signed with release keys. However, they do not pass SafetyNet and Play Integrity out of the box.

### Q4: How do I update to another release of LineageOS ?

Answer: Simply download the latest .zip package of LineageOS available here from your smartphone and then go to Settings -> System -> System Update -> Click on the three dots -> Local update and select the downloaded .zip package from here. It will run the update process automatically afterwards.

### Q5: I've followed the steps for updating LineageOS localy but the update disapeared from the list before I clicked on the reboot option from the Updater

Answer: It's a known bug with LineageOS updater with local updates, simply follow again the steps to add the LineageOS .zip packages from your smartphone storage into the updater and the update will be available again from the Updater app.

### Q6: How long can I expect a new release of LineageOS ?

Answer: Most likely the following month or a few weeks later if it's not an HOTFIX release, you won't have an exact date/time however since I do this out of my free time.

## Copyrights

Your warranty is now voided and I am not responsible for any bricks or bootloops.

Any appropriation/stealing and/or unauthorized redistribution of this work without consent is strictly forbidden.
