#
# Copyright (C) 2016 The CyanogenMod Project
# Copyright (C) 2017 The LineageOS Project
# Copyright (C) 2026 ReQo (SM-J320H / j3x3g)
#

# Inherit from common platform config
-include device/samsung/sharkls-common/BoardConfigCommon.mk

# SC8830 3G WCDMA (SM-J320H)
TARGET_BOOTLOADER_BOARD_NAME := SC8830
TARGET_OTA_ASSERT_DEVICE := j3x3g,SM-J320H

# Custom 3G WCDMA RIL class
BOARD_RIL_CLASS := ../../../device/samsung/j3x3g/ril/java/

# Native SC8830 3G AT bridge via stock libsecril-client.so (@Multiclient)
BOARD_SPRD_USE_SECRIL_AT := true

# GPL source 3.10.65 kernel + separated DTB + Samsung DHTB bootimg.mk
TARGET_KERNEL_SOURCE := kernel/samsung/j3x3g
TARGET_KERNEL_CONFIG := j3x3g-dt_defconfig
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_KERNEL_MODULES := SPRD_MODULES
BOARD_KERNEL_SEPARATED_DT := true
TARGET_CUSTOM_DTBTOOL := dtbToolSprd
BOARD_CUSTOM_BOOTIMG_MK := device/samsung/j3x3g/bootimg.mk

# Init
TARGET_INIT_VENDOR_LIB := libinit_j3x3g
TARGET_RECOVERY_DEVICE_MODULES := libinit_j3x3g

# Partition & kernel configuration
BOARD_KERNEL_CMDLINE := console=ttyS1,115200n8
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_FLASH_BLOCK_SIZE := 131072

# 720p H.264 video: 28-byte kMetadataBufferTypeCameraSource ONLY in libstagefright/omx
BOARD_USE_CAMCORDER_GRALLOC_SOURCE := true
TARGET_USES_MEDIA_EXTENSIONS := false

TARGET_SYSTEM_PROP := device/samsung/j3x3g/system.prop

# SELinux v28 enforcing rules
BOARD_SEPOLICY_DIRS += device/samsung/j3x3g/sepolicy
