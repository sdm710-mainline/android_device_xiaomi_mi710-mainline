#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

COMMON_PATH := device/xiaomi/mi710-mainline

# Security
# The QSEE keymaster and gatekeeper (HIDL) replace the software ones,
# which the common options pick unless this is set before they are read
TARGET_SUPPORTS_HARDWARE_BACKED_SECURITY := true

# Inherit from mainline/qcom-common
$(call inherit-product, device/mainline/qcom-common/mainline_qcom-common.mk)

# Bootanimation
TARGET_BOOTANIMATION_HALF_RES := true

# Charger
# Reboot on the power key instead of continuing from charger mode into
# Android: on that path usbd exits (ro.bootmode stays charger) and adb
# does not come up.
PRODUCT_ODM_PROPERTIES += \
    ro.enable_boot_charger_mode=0

# Dalvik heap
$(call inherit-product, frameworks/native/build/phone-xhdpi-6144-dalvik-heap.mk)

# Disable
TARGET_SUPPORTS_SUSPEND ?= false

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# HIDL
# The keymaster and gatekeeper HALs are HIDL
PRODUCT_HIDL_ENABLED := true

PRODUCT_PACKAGES += \
    hwservicemanager \
    vndservicemanager

# Images
PRODUCT_BUILD_BOOT_IMAGE := true
PRODUCT_BUILD_RAMDISK_IMAGE := true
PRODUCT_BUILD_RECOVERY_IMAGE := true

# Init
PRODUCT_PACKAGES += \
    fstab.mi710 \
    fstab.mi710.ramdisk \
    init.mi710.rc \
    init.recovery.mi710.rc \
    ueventd.mi710.rc

$(call soong_config_set,libinit,vendor_init_lib,//$(COMMON_PATH):init_mi710_mainline)

PRODUCT_PACKAGES += \
    use_memfd.rc

# Kernel
PRODUCT_COPY_FILES += \
    $(COMMON_PATH)/modprobe/modules.blocklist:$(TARGET_COPY_OUT_VENDOR_DLKM)/lib/modules/modules.blocklist

PRODUCT_PACKAGES += \
    modules.load.normal

PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Overlays
DEVICE_PACKAGE_OVERLAYS += \
    $(COMMON_PATH)/overlays/overlay

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml

# QSEECOM
# The RPMB listener qseecomd loads by name, in place of the stock one
PRODUCT_PACKAGES += \
    librpmb_mainline

# Scoped Storage
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 33

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(COMMON_PATH) \
    kernel/mainline/configs

# Inherit from the proprietary version
$(call inherit-product, vendor/xiaomi/mi710-mainline/mi710-mainline-vendor.mk)
