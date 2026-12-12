$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, vendor/twrp/config/common.mk)
$(call inherit-product, device/realme/lunaa/device.mk)

PRODUCT_DEVICE := lunaa
PRODUCT_NAME := twrp_lunaa
PRODUCT_BRAND := realme
PRODUCT_MODEL := RMX3363
PRODUCT_MANUFACTURER := realme
