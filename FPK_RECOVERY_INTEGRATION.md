# SHRP boots-ok + FPK v1 integration

## Working base

This integration branch is based on `shrp-boots-ok` at commit
`f218c7a621116d749f0d0108405eacd75a2c01a2`.

The original `shrp-boots-ok` branch is kept unchanged. Product identity remains
`omni_a35x` / `omni_a35x-eng`; do not rename it to `twrp_a35x` unless the
manifest and product definitions are deliberately migrated together.

## Ported recovery fixes

- Corrected the external SD fstab source/mount-point order.
- Corrected the USB OTG fstab entry to use `voldmanaged=usb:auto`.
- Replaced the old A54-assumption TEE extraction script with the A35-oriented
  bounded extraction logic from the crypto-fix work: waits for the vendor mapper,
  validates the complete required trustlet set, and only sets `crypto.ready=1`
  after successful copies.
- Removed duplicate KeyMint and Gatekeeper service declarations from their
  vendor init rc files; their recovery-specific service declarations remain in
  `init.recovery.teegris.rc`.

These are source-level integrations. They do not prove successful FBE
decryption; device testing and init/SELinux logs are still required.

## FPK v1 kernel candidate

The verified artifact selected for the first FPK integration is Actions artifact
`18087073902` from the kernel repository, Android 15, `fpk=1`, `ksu=0`,
kernel release `5.15.153`.

- Image SHA-256:
  `76b108ec2a0ee928051eaabfd41b0f8506de85ff4d09ecc022034f0eea16d64f`
- Source branch: `fix/android15-sysroot-toolchain`
- The sync workflow changes only `prebuilt/Image`.

The artifact also contains one raw `s5e8835.dtb` and three DTBO overlays.
The recovery tree expects packaged `dtb.img` and `dtbo.img`; those are not
replaced until their exact image format, board-revision selection and current
known-good data are compared.

## Vendor fstab and firmware crypto resources

The device tree currently contains `recovery.fstab`, but not the original
firmware `vendor/etc/fstab.*` source file. The existing `/data` entry must
therefore be treated as a recovery fstab configuration, not as a verified copy
of the stock vendor fstab.

Do not bulk-copy files from the 1.43 GB `Resources.zip` release asset. First
identify the exact A356E Android 15/U4 vendor fstab, KeyMint/Gatekeeper
services and libraries, TEEGris trustlet files, SELinux labels and their
dependencies. Only device-matched files should be brought into the recovery
ramdisk. Avoid A54-specific binaries or UUID assumptions.

## Build identity

The device tree remains Omni/SHRP:

- Product: `omni_a35x`
- Lunch: `omni_a35x-eng`
- Recovery fstab: `recovery.fstab`

A builder must use the lunch target exported by the device tree and must not
hard-code `twrp_a35x-bp2a-eng` for this branch.
