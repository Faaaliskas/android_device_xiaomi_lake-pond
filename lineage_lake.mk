#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from lake device
$(call inherit-product, device/xiaomi/lake/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := lineage_lake
PRODUCT_DEVICE := lake
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := Redmi 14C

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="vnd_lake-user 15 OS3.0.307.0.WGTMIXM release-keys" \
    BuildFingerprint=Redmi/lake/lake:15/OS3.0.307.0.WGTMIXM/OS3.0.307.0.WGTMIXM:user/release-keys

# Maintainer
PRODUCT_SYSTEM_PROPERTIES += \
    ro.lineage.maintainer=visEXE

# Maintainer name for crDroid / LineageOS
PRODUCT_PROPERTY_OVERRIDES += \
    ro.crdroid.maintainer=visEXE \
    ro.lineage.maintainer=visEXE
