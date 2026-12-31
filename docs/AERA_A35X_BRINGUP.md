# AERA bring-up — Samsung Galaxy A35 5G (SM-A356E)

Status: initial AERA 16.0 product scaffold. This is a compile bring-up branch, not a validated flash image.

## Source and target

- Device: Samsung Galaxy A35 5G, SM-A356E, codename `a35x` / `essi`.
- Firmware reference: `A356EXXU4BYDC`, Android 15 / One UI 7.
- Device tree branch: `work/aera-a35x-a15-bringup`.
- AERA source branch: `aera-16.0` (Android 16.0.0_r1 manifest baseline).
- Product: `twrp_a35x`.
- Vendor compatibility currently declared as VNDK 33; shipping API 32.
- Recovery image limit retained from the device tree: 100663296 bytes.

AERA 16.0 is the recovery source baseline. It does not change the installed ROM. Successful compilation does not prove that the recovery boots, mounts every partition, or decrypts userdata.

## Build

Start in a clean AERA workspace:

```sh
mkdir -p ~/android/AERA_16.0
cd ~/android/AERA_16.0
repo init -u https://github.com/AERA-Recovery/android_manifest.git -b aera-16.0
repo sync -c --force-sync --no-clone-bundle --no-tags -j4

git clone -b work/aera-a35x-a15-bringup \
  https://github.com/christiandroid20/shrp_device_samsung_a35x.git \
  device/samsung/a35x

export AERA_BUILD_DEVICE=a35x
source build/envsetup.sh
lunch twrp_a35x-eng
m -j"$(nproc)" recoveryimage
```

Expected output location:

```
out/target/product/a35x/recovery.img
```

Inspect the artifact size and image header before any device test. Do not flash it until the stock recovery header, DTB/DTBO arrangement, partition budget and restore path have been confirmed from the U4 firmware.

## Included in this scaffold

- AERA product and lunch target.
- A35 platform identity `erd8835`.
- Shipping API 32 and Vendor VNDK 33 declarations.
- A/B recovery behavior enabled; the exact OTA partition list is deliberately not guessed.
- AERA crypto build integration enabled, but Samsung TEEGRIS runtime integration is not yet certified.
- Fastbootd, LP tools, repack tools, logging and adaptive UI configuration.
- Legacy `postrecoveryboot.sh` omitted from this AERA branch because it can rewrite the boot partition; the device has a dedicated recovery partition.

## Not enabled yet

- Qualcomm-specific crypto flags or QSEE services.
- WLAN, audio, fingerprint, mobile data and vendor GPU acceleration.
- Vendor-boot recovery mode.
- A guessed `system_dlkm` super-group entry.
- Any claim of FBE/metadata decryption.

These require evidence from the exact U4 firmware and runtime logs. Keep the SHRP known-good branch unchanged.
