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

PRODUCT_SHIPPING_API_LEVEL := 30
