# A35X Samsung firmware integration (Android 15 U4)

## Scope and baseline

Target: Samsung Galaxy A35 5G, SM-A356E, codename a35x, Exynos 1380.

- Android 15 U4 build: A356EXXU4BYDC
- Region package used for the current baseline: ZTO
- Bootloader revision: U4

Do not mix this recovery's kernel, DTB/DTBO, modules, fstab, Keymaster/TEE components, or firmware with Android 16 U5 or Android 17 inputs. A new firmware baseline needs its own intake and validation record.

## Repository state

The existing shrp-boots-ok lineage is the known booting recovery baseline. This integration branch is based on the FPK crypto-integration work branch; preserve the booting baseline and do not replace known-good prebuilts until a candidate passes comparison and device testing.

The device tree carries a stock-derived kernel and module set. Kernel and module vermagic must match exactly. DTB and DTBO must be compared against the same firmware build before replacement.

## Samsung components to investigate

These are integration targets, not proof that they already work in recovery:

- FBE / metadata encryption and Samsung ODE key partitions (keydata, keyrefuge, keystorage)
- Keymaster / KeyMint and TEEGRIS startup, including required init services and trustlets
- UFS/block and filesystem support, including F2FS, EXT4, EROFS and logical partitions
- USB, MTP, ADB, fastbootd and Samsung Download Mode handling
- Samsung-specific partition layout, EFS handling and recovery fstab entries

Do not assume Android's normal KeyMint service alone can decrypt Samsung wrapped keys. Confirm the complete chain: kernel crypto support, fstab flags, init order, TEE/keymaster service, permissions, SELinux policy and vold/recovery integration.

## Proprietary firmware policy

Do not commit Samsung proprietary binaries, firmware, trustlets, modem files, or extracted vendor images to this public device-tree repository unless redistribution rights are explicitly established. Commit source-available configuration, extraction scripts, file manifests, checksums, provenance metadata and documentation.

Extract required files locally from the exact A356E U4 stock firmware or a device running that same build. Keep extracted vendor files in the local Android build tree (normally vendor/samsung/a35x) or another access-controlled location. Never silently substitute A356B, another bootloader revision, or a different Android release.

## Required intake record

Before changing recovery prebuilts, record:

1. Exact AP/BL/CP/CSC package identity and SHA-256 values.
2. Model and build properties proving SM-A356E / A356EXXU4BYDC.
3. Partition inventory and image formats, including whether super is sparse/raw and its logical partitions.
4. Kernel release, vermagic for every included module, and module dependency list.
5. SHA-256 for stock boot, vendor_boot, recovery (if present), dtbo, and extracted DTB.
6. Stock fstab, init rc files, VINTF manifests, KeyMint/Keymaster service files and SELinux policy references.
7. Source-to-destination mapping for each proprietary file, with ABI, version, dependency and license/redistribution status.

## Validation gates

- Static: fstab paths and flags, partition names, module dependencies, VINTF consistency, init service paths and SELinux file contexts.
- Build: recovery image builds reproducibly from pinned source revisions.
- Boot: recovery boots on the exact A356E U4 device.
- Storage: all expected block devices and logical partitions enumerate correctly.
- Crypto: encrypted /data decrypts with the user's credential and reboots/re-locks correctly; no decryption claim before this passes.
- Safety: backup/restore, ADB, MTP and reboot targets work; no destructive test on the only user data copy.

## Current known risks

The existing recovery fstab and TEEGRIS integration notes identify Samsung ODE and wrapped-key handling as unresolved. Treat those as explicit blockers for a fully working recovery claim. Do not mark encryption fixed from a successful compile or boot alone.
