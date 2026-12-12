DEVICE_PATH := device/realme/lunaa

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := kryo300
TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := kryo300

# Platform
TARGET_BOARD_PLATFORM := lahaina
TARGET_BOOTLOADER_BOARD_NAME := lahaina
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# Kernel (prebuilt from stock; dtb, cmdline and modules come from stock vendor_boot, header v3)
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
BOARD_BOOT_HEADER_VERSION := 3
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_KERNEL_PAGESIZE := 4096
BOARD_RAMDISK_USE_LZ4 := true

# Recovery lives in boot
BOARD_USES_RECOVERY_AS_BOOT := true
TARGET_NO_RECOVERY := true
BOARD_INCLUDE_RECOVERY_DTBO := false
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := false
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab

# Partitions
BOARD_BOOTIMAGE_PARTITION_SIZE := 201326592
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 201326592
BOARD_DTBOIMG_PARTITION_SIZE := 25165824
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_COPY_OUT_VENDOR := vendor

# Dynamic partitions. Only the super size is declared: the build system rejects Realme's my_* names
# in a group list, and update_engine takes the real group from the payload
# (qti_dynamic_partitions, 10196353024 = super - 4 MiB, verified against the OTA manifest).
BOARD_SUPER_PARTITION_SIZE := 10200547328

# AVB
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

# TWRP
# Realme OTAs declare pre-device=RE54ABL1; this product is named lunaa.
TARGET_OTA_ASSERT_DEVICE := RE54ABL1,RMX3363,RMX3360,lunaa
RECOVERY_SDCARD_ON_DATA := true
TW_THEME := portrait_hdpi
TW_DEFAULT_BRIGHTNESS := 1000
TW_MAX_BRIGHTNESS := 2784
TW_BRIGHTNESS_PATH := /sys/class/backlight/panel0-backlight/brightness
TW_USE_TOOLBOX := true
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true
# Kernel has no MTP gadget function (no USB_CONFIGFS_F_MTP): MTP cannot work.
TW_EXCLUDE_MTP := true
TW_INCLUDE_NTFS_3G := true
TW_INCLUDE_FASTBOOTD := true
TW_HAS_NO_RECOVERY_PARTITION := true
TW_EXTRA_LANGUAGES := true
TARGET_USES_MKE2FS := true
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
TARGET_USE_CUSTOM_LUN_FILE_PATH := /config/usb_gadget/g1/functions/mass_storage.0/lun.%d/file
TW_NO_SCREEN_BLANK := true
# Punch-hole camera at x72-139, y39-106 on the 1080x2400 panel (stock ro.oppo.screenhole.positon):
# shift the whole GUI below it.
TW_Y_OFFSET := 110
TW_H_OFFSET := -110
# The crypto build links TWRP against libresetprop; the relink step doesn't pick it up on its own.
TW_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/libresetprop.so

# CPU temperature: thermal_zone0 is a modem sensor (reads 0). On this kernel thermal_zone46 is cpu-1-0-usr
# (the big cluster); the index is fixed because TWRP boots its own prebuilt kernel.
TW_CUSTOM_CPU_TEMP_PATH := /sys/class/thermal/thermal_zone46/temp
# /data is f2fs with wrapped-key (hardware) FBE + wrapped-key metadata encryption (see stock fstab).
# Decryption needs the Qualcomm secure stack: qseecomd + keymaster 4.1 + gatekeeper from stock (bundled in
# recovery/root/system/bin) and keystore2 from TWRP. Services and prepdecrypt come from device/qcom/twrp-common.
BOARD_USES_QCOM_FBE_DECRYPTION := true
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
BOARD_USES_METADATA_PARTITION := true
# Keymaster only accepts the ROM's FBE key blob as-is when the OS/vendor patch level we report equals the one the ROM
# created/upgraded it with; anything newer makes it answer KEY_REQUIRES_UPGRADE (-62) and the upgrade then fails
# (-8), so metadata decryption fails. Match the ported ROM (RMX3853 A16: ro.build.version.security_patch and
# ro.vendor.build.security_patch both 2026-10-01); the boot patch level comes from the stock boot header (2024-07-05).
PLATFORM_VERSION := 16
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH := 2026-10-01
VENDOR_SECURITY_PATCH := 2026-10-01
BOOT_SECURITY_PATCH := 2024-07-05
# The bootloader derives keymaster's boot patch level from the boot image header: keep it identical to the stock boot.img
# the ROM ran with (os 12.0.0, patch 2024-07-05), independent of the system values above.
BOARD_MKBOOTIMG_ARGS += --os_version 12.0.0 --os_patch_level 2024-07-05

# TWRP otherwise adds twrpfastboot=1 to the boot cmdline, which disables first-stage init's switch to the installed
# ROM on a normal boot (ForceNormalBoot) and always lands in TWRP. We want boot_a to boot the ROM unless recovery is requested.
TW_NO_FASTBOOT_BOOT := true

# The Oplus qseecom driver reads oplusboot.rpmb_enabled=0/1 from the kernel cmdline (the bootloader adds it on a normal
# boot, not for this image); without it the kernel logs "fail to get oplusboot.rpmb_enabled in bootargs" and the keymaster TA
# cannot use RPMB (generateKey fails with SECURE_HW_COMMUNICATION_FAILED). The ROM reports persist.vendor.rpmb.enable.state=1.
# (BOARD_KERNEL_CMDLINE only reaches vendor_boot for header v3, which this tree does not build: pass it to mkbootimg.)
BOARD_MKBOOTIMG_ARGS += --cmdline oplusboot.rpmb_enabled=1

# Battery percentage: TWRP defaults to the health HAL, which is not running in this recovery.
# Read /sys/class/power_supply/battery directly instead (works once the ADSP is up, see init.recovery.qcom.rc).
TW_USE_LEGACY_BATTERY_SERVICES := true

# Tap haptics: ship the QTI AIDL vibrator HAL (InputFFDevice on qcom-hv-haptics) and let TWRP call it.
# FQNAME defaults to IVibrator/default, which is what vendor.qti.hardware.vibrator.service registers.
TW_SUPPORT_INPUT_AIDL_HAPTICS := true
# qcom-hv-haptics ignores the effect length and keeps buzzing until the next effect/stop, so TWRP must call off().
TW_SUPPORT_INPUT_AIDL_HAPTICS_FIX_OFF := true
TW_RECOVERY_ADDITIONAL_RELINK_VENDOR_HW_BINARY_FILES += \
    $(TARGET_OUT_VENDOR_EXECUTABLES)/hw/vendor.qti.hardware.vibrator.service
TW_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += \
    $(TARGET_OUT_VENDOR_SHARED_LIBRARIES)/vendor.qti.hardware.vibrator.impl.so \
    $(TARGET_OUT_VENDOR_SHARED_LIBRARIES)/libqtivibratoreffect.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.vibrator-V1-ndk_platform.so
TARGET_RECOVERY_DEVICE_MODULES += \
    vendor.qti.hardware.vibrator.service \
    vendor.qti.hardware.vibrator.impl \
    libqtivibratoreffect
