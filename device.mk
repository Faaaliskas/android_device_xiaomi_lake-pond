#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/xiaomi/lake

# Shipping API level (matches stock OS3.0.307.0.WGTMIXM vendor SDK 35)
PRODUCT_SHIPPING_API_LEVEL := 35

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Virtual A/B (prevents Error 7 kNotEnoughSpace when flashing over stock HyperOS)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

# A/B
AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=erofs \
    POSTINSTALL_OPTIONAL_system=true

# Boot control & OTA sideload
PRODUCT_PACKAGES += \
    android.hardware.boot-service.default_recovery \
    android.hardware.fastboot-service.example_recovery \
    update_engine_sideload \
    snapuserd

# Recovery touch modules, firmware & init rc
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery/root/init.recovery.mt6768.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6768.rc \
    $(LOCAL_PATH)/recovery/root/system/etc/recovery.fstab:$(TARGET_COPY_OUT_RECOVERY)/root/system/etc/recovery.fstab \
    $(foreach f,$(wildcard $(LOCAL_PATH)/recovery/root/vendor/lib/modules/*.ko),$(f):$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/modules/$(notdir $(f))) \
    $(foreach f,$(wildcard $(LOCAL_PATH)/recovery/root/vendor/firmware/*.bin),$(f):$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/$(notdir $(f)))

# Properties
TARGET_VENDOR_PROP += device/xiaomi/lake/vendor.prop

# Rootdir (stock init rc files, fstab, ueventd)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6768:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.mt6768 \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6768:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.mt6768 \
    $(LOCAL_PATH)/rootdir/etc/ueventd.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.rc \
    $(LOCAL_PATH)/rootdir/etc/init.mt6768.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.mt6768.rc \
    $(LOCAL_PATH)/rootdir/etc/init.mt6768.usb.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.mt6768.usb.rc \
    $(LOCAL_PATH)/rootdir/etc/init.project.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.project.rc \
    $(LOCAL_PATH)/rootdir/etc/init.modem.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.modem.rc \
    $(LOCAL_PATH)/rootdir/etc/init.connectivity.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.connectivity.rc \
    $(LOCAL_PATH)/rootdir/etc/init.connectivity.common.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.connectivity.common.rc \
    $(LOCAL_PATH)/rootdir/etc/init.mtkgki.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.mtkgki.rc \
    $(LOCAL_PATH)/rootdir/etc/init.sensor_1_0.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.sensor_1_0.rc \
    $(LOCAL_PATH)/rootdir/etc/init.cgroup.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.cgroup.rc

# Audio configs
PRODUCT_COPY_FILES += \
    $(foreach f,$(wildcard $(LOCAL_PATH)/configs/audio/*.xml),$(f):$(TARGET_COPY_OUT_VENDOR)/etc/$(notdir $(f)))

# Media configs
PRODUCT_COPY_FILES += \
    $(foreach f,$(wildcard $(LOCAL_PATH)/configs/media/*.xml),$(f):$(TARGET_COPY_OUT_VENDOR)/etc/$(notdir $(f)))

# Permissions
PRODUCT_COPY_FILES += \
    $(foreach f,$(wildcard $(LOCAL_PATH)/configs/permissions/*.xml),$(f):$(TARGET_COPY_OUT_VENDOR)/etc/permissions/$(notdir $(f)))

# Stock VINTF fragments for vendor HALs. Copied explicitly to override the newer
# AOSP vintf_fragment files installed by the corresponding AOSP HAL modules.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/vintf/standalone/android.hardware.drm-service.clearkey.xml:$(TARGET_COPY_OUT_VENDOR)/etc/vintf/manifest/android.hardware.drm-service.clearkey.xml \
    $(LOCAL_PATH)/configs/vintf/standalone/android.hardware.sensors-multihal.xml:$(TARGET_COPY_OUT_VENDOR)/etc/vintf/manifest/android.hardware.sensors-multihal.xml \
    $(LOCAL_PATH)/configs/vintf/standalone/android.hardware.wifi-service.xml:$(TARGET_COPY_OUT_VENDOR)/etc/vintf/manifest/android.hardware.wifi-service.xml \
    $(LOCAL_PATH)/configs/vintf/standalone/android.hardware.wifi.supplicant.xml:$(TARGET_COPY_OUT_VENDOR)/etc/vintf/manifest/android.hardware.wifi.supplicant.xml

# Keep stock legacy HIDL fingerprint@2.1 and keymaster@4.1 allowed at FCM 202404.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/vintf/compatibility_matrix_legacy.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/vintf/compatibility_matrix.legacy.xml


# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Inherit vendor blobs when available
$(call inherit-product-if-exists, vendor/xiaomi/lake/lake-vendor.mk)

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Display
TARGET_SCREEN_HEIGHT := 1640
TARGET_SCREEN_WIDTH := 720
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi

# Offline charging (charger mode) & DT2W helper
# Note: vendor android.hardware.health-service.example is copied from stock (Android 15 libc++ compat)
PRODUCT_PACKAGES += \
    charger_res_images \
    android.hardware.health-service.example_recovery \
    xiaomi_dt2w \
    android.hardware.lights-service.lake

# Legacy HIDL support (required by stock Keymaster 4.1 beanpod HAL)
PRODUCT_PACKAGES += \
    hwservicemanager

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/init/hwservicemanager_fix.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/hwservicemanager_fix.rc

# Vendor Health AIDL HAL manifest & init rc (binary comes from stock vendor blobs)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/init/android.hardware.health-service.example.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/android.hardware.health-service.example.rc

# GKI 6.6 kernel on legacy target-level 7 MT6768 vendor
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Use AOSP LatinIME keyboard (avoids crashing Gboard preload)
PRODUCT_PACKAGES += \
    LatinIME

# OCP8132 software PWM flashlight driver (100 Hz default)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt/ocp8132_pwm.ko:$(TARGET_COPY_OUT_VENDOR)/lib/modules/ocp8132_pwm.ko

# VoLTE / IMS (matches gale/emerald + stock HyperOS)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.telephony.ims.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.ims.xml \
    $(LOCAL_PATH)/configs/ims/com.mediatek.ims.config.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/sysconfig/com.mediatek.ims.config.xml \
    $(LOCAL_PATH)/configs/ims/privapp-permissions-mediatek-ims.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-mediatek-ims.xml
