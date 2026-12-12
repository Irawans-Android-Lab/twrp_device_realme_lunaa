# TWRP device tree for the Realme GT Master Edition (RMX3363, `lunaa`)

SM7325 (lahaina), A/B with Virtual A/B and dynamic partitions. The kernel is the stock 5.4.254 one,
prebuilt. There is no recovery partition, so TWRP is the boot image (header v3, 192 MiB) and the stock
`vendor_boot` still provides the dtb and kernel command line.

Tested with a ported Android 16 ROM (RMX3853) on slot A, bootloader unlocked.

## What works

- Display, touch, brightness
- Battery percentage and charging state (needs the ADSP, see `init.recovery.qcom.rc`)
- adb, fastbootd, reboot to recovery / bootloader / fastbootd
- Tap vibration through the QTI vibrator HAL
- Boot control HAL, so slot switching and `update_engine_sideload` work
- Logical partitions (system, vendor, my_*, ...) mount fine
- `/data`: metadata encryption and FBE unlock, with no lock screen credential and with a pattern or PIN
- Booting the ROM from the same image when it sits in `boot_a` (see Flashing)

## What does not

- MTP. The kernel has no `USB_CONFIGFS_F_MTP`.
- Fingerprint unlock. Only the pattern, PIN or password is checked.
- The clock. The RTC counts from 1970 and `time_daemon` doesn't run in recovery, so use
  `adb shell date -s` if you need the right time.
- USB OTG is untested. `/dev/block/sdg1` in the fstab is a guess.

OTA `payload.bin` flashing worked on an earlier build and has not been run again since the later changes.

## Building

```
source build/envsetup.sh
lunch twrp_lunaa-eng
export ALLOW_MISSING_DEPENDENCIES=true LC_ALL=C
mka bootimage -j8      # out/target/product/lunaa/boot.img
```

Run it under bash, `mka` is not available in zsh.

Two things that cost time: if a library changes but the ramdisk keeps the old one, delete
`out/target/product/lunaa/recovery/root/relink_*-timestamp` and build again. And the build does not notice
a file that was removed from the tree. Delete it from `out/target/product/lunaa/recovery/root` and remove
`ramdisk-recovery.img` and `boot.img` to force a repack.

## Flashing

```
fastboot flash boot_a out/target/product/lunaa/boot.img    # boot_b if the ROM is on slot B
fastboot reboot recovery
```

A normal boot goes on into the installed ROM, a recovery boot (`adb reboot recovery`) stays in TWRP. This
needs `TW_NO_FASTBOOT_BOOT := true`. Otherwise TWRP adds `twrpfastboot=1` to the command line and first
stage init never switches to the ROM.

TWRP writes `boot-recovery` to `misc` on every start. `tw_reboot` clears it again when you pick
Reboot > System (see the `bootable/recovery` change). If you test a stock boot from fastboot, erase `misc` first.

## Boot modules

The kernel has no module signing but also no `CONFIG_MODULE_FORCE_LOAD`, so a module from another
build cannot be loaded. `recovery/root/lib/modules` therefore carries the boot-critical modules (UFS,
clocks, pinctrl, msm_drm and so on) from the same stock build as `prebuilt/kernel`. The boot ramdisk is
unpacked after the ROM's `vendor_boot` ramdisk, so these override whatever the ROM ships. If you update the
kernel, update the modules from the same dump.

## Decryption

`/data` is f2fs with hardware-wrapped-key FBE and wrapped-key metadata encryption. The keys are unwrapped
through keystore2, the stock QTI keymaster 4.1 HAL, `qseecomd` and the TrustZone keymaster app. Service
start-up comes from `device/qcom/twrp-common` (`BOARD_USES_QCOM_FBE_DECRYPTION`, plus `qcom_decrypt` and
`qcom_decrypt_fbe` in `device.mk`). The stock binaries and libraries live in `recovery/root/system`.
A library that `qseecomd` loads with `dlopen` won't show up in `readelf`, so check `logcat` for
`dlopen failed` after adding a blob.

These device specific bits were each needed:

1. `/dev/qseecom` and the RPMB node `/dev/0:0:0:49476` have to be owned by `system`
   (`recovery/root/ueventd.qcom.rc`). `qseecomd` drops to that uid, and with the default `root:root 0600`
   no listener registers and every keymaster call fails with `SECURE_HW_COMMUNICATION_FAILED`.
2. `prepdecrypt.setpatch` is set to false. The script would copy the patch level from `/vendor/build.prop`
   (2024-07-05) but the ROM runs with 2026-10-01 and its key is bound to that, otherwise keymaster
   asks for a key upgrade (`KEY_REQUIRES_UPGRADE`). The values come from `BoardConfig.mk` instead
   (OS and vendor 2026-10-01, boot 2024-07-05 through the boot image header).
3. `vendor.gatekeeper.disable_spu` is set to true. The ROM gets it from its vendor `build.prop`, TWRP does
   not read that file. Without it the gatekeeper HAL tries to allocate secure processor memory from ION
   heap 14, which this boot doesn't have, and aborts on every verify. TWRP then only prints
   `gatekeeper verification failed`, even with the right pattern.
4. `persist` is mounted at `/persist` and bind mounted to `/mnt/vendor/persist`. The keymaster app keeps
   its rollback counter in secure storage that `qseecomd` serves from there. Mounting it only at
   `/mnt/vendor/persist` makes TWRP's own read-only mount of `/persist` fail with EBUSY.
5. The ROM's `keymasterd` listener is started once `qseecomd` has registered its listeners.
6. `oplusboot.rpmb_enabled=1` is passed to mkbootimg (`BOARD_KERNEL_CMDLINE` doesn't reach `boot.img` with
   header v3). I could not show that it is still needed after fix 1.

Things that did not help: loading the ROM's `spcom` / `spss_utils` modules (the kernel has no matching
symbols and the device tree has no nodes for them), and reporting a far future patch level.

## Notes

- fastbootd waits for the health HAL and the boot HAL before it opens its USB endpoints.
- A shell started from adbd dies when TWRP stops adbd. Run such tests as an init service.
