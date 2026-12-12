LOCAL_PATH := device/realme/lunaa

# A/B, Virtual A/B, dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true
ENABLE_VIRTUAL_AB := true

AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot vendor_boot dtbo vbmeta vbmeta_system vbmeta_vendor \
    system system_ext vendor product odm \
    my_product my_engineering my_stock my_heytap my_carrier my_region my_bigball my_manifest

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier \
    otapreopt_script

PRODUCT_PACKAGES_DEBUG += update_engine_client

PRODUCT_SOONG_NAMESPACES += \
    device/realme/lunaa \
    hardware/qcom/bootctrl \
    device/qcom/common/gpt-utils

# Slot control: AOSP boot 1.0 HAL wraps the legacy bootctrl module (see Android.bp); no fstab needed
PRODUCT_PACKAGES += \
    android.hardware.boot@1.0-impl \
    android.hardware.boot@1.0-impl.recovery \
    android.hardware.boot@1.0-service \
    android.hardware.boot@1.1 \
    android.hardware.boot@1.1.recovery \
    android.hardware.boot@1.2 \
    android.hardware.boot@1.2.recovery \
    bootctrl.lahaina \
    bootctrl.lahaina.recovery \
    libgptutils

PRODUCT_SHIPPING_API_LEVEL := 30
