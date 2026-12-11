#
# Copyright (C) 2016 The CyanogenMod Project
# Copyright (C) 2018 The LineageOS Project
# Copyright (C) 2026 ReQo (SM-J320H / j3x3g)
#

# Device overlays
DEVICE_PACKAGE_OVERLAYS += device/samsung/j3x3g/overlay

# Stock 3G WCDMA audio configs
PRODUCT_COPY_FILES += \
    device/samsung/j3x3g/configs/audio/audio_hw.xml:system/etc/audio_hw.xml \
    device/samsung/j3x3g/configs/audio/audio_para:system/etc/audio_para \
    device/samsung/j3x3g/configs/audio/audio_policy.conf:system/etc/audio_policy.conf \
    device/samsung/j3x3g/configs/audio/codec_pga.xml:system/etc/codec_pga.xml \
    device/samsung/j3x3g/configs/audio/tiny_hw.xml:system/etc/tiny_hw.xml

# Stock Broadcom BCM47520 GPS configs
PRODUCT_COPY_FILES += \
    device/samsung/j3x3g/configs/gps/gps.conf:system/etc/gps.conf \
    device/samsung/j3x3g/configs/gps/gps.xml:system/etc/gps.xml

# Proprietary vendor blobs (first-wins)
$(call inherit-product-if-exists, vendor/samsung/j3x3g/j3x3g-vendor.mk)

# Clean j3x3g 3G ramdisk .rc / fstab / ueventd files
$(call inherit-product, device/samsung/j3x3g/rootdir/rootdir.mk)

# Common SC8830 platform packages & configs
$(call inherit-product, device/samsung/sharkls-common/sharkls.mk)

# j3x3g compiled shims & RIL/GPS support
PRODUCT_PACKAGES += \
    librilshim \
    libgpsshim \
    libsecnativefeature

# Maintainer & RIL default properties

ADDITIONAL_DEFAULT_PROPERTIES += \
    ro.reqo.boot_ver=v54 \
    ro.adb.secure=1 \
    ro.secure=1 \
    rild.libpath=/system/lib/libreference-ril_sp.so \
    rild.libpath2=/system/lib/libreference-ril_sp.so
