# FPK Recovery — A35x U4 / Android 15 firmware audit

## Scope and safety

This is an evidence-only integration checkpoint based on the stock SM-A356E U4 / Android 15 firmware inspected on 2026-12-30. It records verified configuration and identifies follow-up work. It does not claim that recovery decryption works and does not add or replace proprietary binaries.

The known-booting SHRP baseline is preserved in `shrp-boots-ok`. This work is isolated on `work/fpk-u4-a15-fbe-audit`.

## Verified vendor filesystem metadata

Source image: `vendor.img`

- Filesystem: EROFS
- Block size: 4096 bytes
- Block count: 274393
- Inode count: 2026
- Root NID: 51
- UUID: `c13ea587-1c4c-5f5c-9997-a1785f98797e`
- Compatible features reported: `sb_csum`, `mtime`

## Verified stock /data fstab configuration

The inspected `/etc/fstab.s5e8835` entry declares:

- Source: `/dev/block/by-name/userdata`
- Mount point: `/data`
- Filesystem: `f2fs`
- Mount option includes `inlinecrypt`
- File encryption: `aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized+wrappedkey_v0`
- Metadata encryption: `aes-256-xts:wrappedkey_v0`
- Key directory: `/metadata/vold/metadata_encryption`
- fs_mgr flags include late mount, wait, check, quota, reserved size, checkpoint and fscompress.

These are stock declarations, not proof that SHRP can currently unlock userdata.

## Verified vendor init / VINTF evidence

The vendor image inventory and inspected files identify:

- `/etc/init/android.hardware.security.keymint-service.rc`
- `/etc/init/android.hardware.gatekeeper@1.0-service.rc`
- `/etc/init/teegris.rc`
- `/etc/init/teegris_tui.rc`
- `/etc/init/vaultkeeper_common.rc`
- `/etc/init/init.s5e8835.rc`
- `/etc/init/vendor_flash_recovery.rc`
- `/etc/vintf/manifest.xml`

The device VINTF manifest declares AIDL KeyMint v2 and Samsung KeyMint extension interfaces, Gatekeeper HIDL v1.0, and Samsung DRK HIDL v2.0. The manifest also reports target-level 7 and SELinux policy version 33.0.

The init configuration includes early and late fstab processing and startup definitions for security services. The exact recovery feasibility of these services remains unverified.

## Existing recovery baseline observations

The baseline `recovery.fstab` already contains the stock-style userdata F2FS encryption parameters and EROFS/EXT4 alternatives for logical partitions. The baseline `init.recovery.teegris.rc` already contains EFS/sec_efs mounts and recovery service declarations for TEEGRIS, KeyMint and Gatekeeper.

An experimental branch, `work/fkeymaster-integration`, contains additional FKeymaster service wiring and a non-blocking TEEGRIS startup sequence. These changes are not merged here because their compatibility with the exact U4 A15 vendor image and their binary/library dependencies have not yet been validated.

## Next validation tasks

1. Inspect the actual U4 A15 `odm.img` directory structure, fstab/init/VINTF files and compare with vendor declarations.
2. Inspect U4 A15 vendor and ODM binaries and shared-library dependencies for TEEGRIS, KeyMint, Gatekeeper and Samsung extensions; do not copy unverified blobs into recovery.
3. Compare the current recovery ramdisk's service definitions and library set against the inspected firmware.
4. Validate kernel support/configuration for F2FS, fscrypt, inline encryption and wrapped-key support against the actual recovery kernel.
5. Review SELinux policy and service contexts before enabling any service.
6. Only after evidence review, prepare minimal, isolated patches and build/test them while preserving the known-booting baseline.

## Explicit non-claims

- No successful FBE decryption has been demonstrated by this audit.
- Presence of KeyMint, Gatekeeper or TEEGRIS in vendor does not by itself prove those services can run in recovery.
- No proprietary binary has been asserted compatible or copied by this checkpoint.
- No userdata formatting, filesystem conversion or source-image modification is part of this work.
