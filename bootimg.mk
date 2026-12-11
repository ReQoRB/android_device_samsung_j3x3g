LOCAL_PATH := $(call my-dir)

include device/samsung/j3x3g/prebuilt/bootimg_params.mk

FLASH_IMAGE_TARGET ?= $(PRODUCT_OUT)/recovery.tar
INSTALLED_BOOTIMAGE_TARGET := $(PRODUCT_OUT)/boot.img
J3X3G_PREBUILT_RECOVERY := device/samsung/j3x3g/prebuilt/recovery.img

DTBTOOL_NAME := $(TARGET_CUSTOM_DTBTOOL)
DTBTOOL := $(HOST_OUT_EXECUTABLES)/$(DTBTOOL_NAME)$(HOST_EXECUTABLE_SUFFIX)
INSTALLED_DTIMAGE_TARGET := $(PRODUCT_OUT)/dt.img
DTB_DIR = $(KERNEL_OUT)/arch/$(KERNEL_ARCH)/boot/dts/

J3X3G_DHTB_SIGNER := device/samsung/j3x3g/dhtb_sign.py
J3X3G_DHTB_HEADER := device/samsung/j3x3g/prebuilt/dhtb_header.bin
J3X3G_STAGED_ROOT := $(PRODUCT_OUT)/root_j3x3g
J3X3G_STAGED_RAMDISK := $(PRODUCT_OUT)/ramdisk_j3x3g.img
J3X3G_SEPOLICY_V28_BUILDER := device/samsung/j3x3g/build_sepolicy_v28.py
J3X3G_SEPOLICY_CONF := $(call intermediates-dir-for,ETC,sepolicy)/policy.conf
J3X3G_SEPOLICY_V28_CONF := $(PRODUCT_OUT)/sepolicy_v28.conf
J3X3G_SEPOLICY_V28 := $(PRODUCT_OUT)/sepolicy_v28
J3X3G_CHECKPOLICY := $(HOST_OUT_EXECUTABLES)/checkpolicy

J3X3G_MKBOOTIMG_ARGS := \
    --base $(J3X3G_BOOT_BASE) \
    --kernel_offset $(J3X3G_KERNEL_OFFSET) \
    --ramdisk_offset $(J3X3G_RAMDISK_OFFSET) \
    --second_offset $(J3X3G_SECOND_OFFSET) \
    --tags_offset $(J3X3G_TAGS_OFFSET) \
    --pagesize $(J3X3G_PAGESIZE) \
    --cmdline "$(J3X3G_CMDLINE)" \
    --dt $(INSTALLED_DTIMAGE_TARGET)

$(INSTALLED_DTIMAGE_TARGET): $(DTBTOOL) $(INSTALLED_KERNEL_TARGET)
	@echo -e ${CL_GRN}"----- Building SPRD separated device tree image (dt.img) ------"${CL_RST}
	$(hide) $(DTBTOOL) $(BOARD_DTBTOOL_ARGS) -o $@ -s $(BOARD_KERNEL_PAGESIZE) -p $(KERNEL_OUT)/scripts/dtc/ $(DTB_DIR)
	$(hide) chmod a+r $@
	@echo -e ${CL_CYN}"Made DT image: $@"${CL_RST}

$(J3X3G_SEPOLICY_V28): $(TARGET_ROOT_OUT)/sepolicy $(J3X3G_CHECKPOLICY) $(J3X3G_SEPOLICY_V28_BUILDER)
	@echo -e ${CL_GRN}"----- Compiling native policyvers=28 SELinux policy (xperm-stripped) ------"${CL_RST}
	$(hide) python3 $(J3X3G_SEPOLICY_V28_BUILDER) $(J3X3G_CHECKPOLICY) $(J3X3G_SEPOLICY_CONF) $(J3X3G_SEPOLICY_V28_CONF) $@

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(MKBOOTFS) $(MINIGZIP) $(INSTALLED_KERNEL_TARGET) $(INSTALLED_RAMDISK_TARGET) $(INSTALLED_DTIMAGE_TARGET) $(J3X3G_DHTB_SIGNER) $(J3X3G_DHTB_HEADER) $(J3X3G_SEPOLICY_V28) $(BOOTIMAGE_EXTRA_DEPS)
	@echo -e ${CL_GRN}"----- Staging j3x3g v54 ramdisk (GPL 3.10.65 modules + native v28 enforcing sepolicy) ------"${CL_RST}
	$(hide) rm -rf $(J3X3G_STAGED_ROOT) $(J3X3G_STAGED_RAMDISK) $@.raw
	$(hide) cp -a $(TARGET_ROOT_OUT) $(J3X3G_STAGED_ROOT)
	$(hide) mkdir -p $(J3X3G_STAGED_ROOT)/lib/modules
	$(hide) rm -f $(J3X3G_STAGED_ROOT)/lib/modules/mali.ko
	$(hide) set -e; for ko in $(J3X3G_STAGED_ROOT)/lib/modules/*.ko; do $(KERNEL_TOOLCHAIN_PATH)strip --strip-unneeded "$$ko"; done
	$(hide) cp -f $(J3X3G_SEPOLICY_V28) $(J3X3G_STAGED_ROOT)/sepolicy
	$(hide) printf '28\n' > $(J3X3G_STAGED_ROOT)/selinux_version
	$(hide) chmod 0644 $(J3X3G_STAGED_ROOT)/sepolicy $(J3X3G_STAGED_ROOT)/selinux_version $(J3X3G_STAGED_ROOT)/lib/modules/*.ko
	$(hide) $(MKBOOTFS) $(J3X3G_STAGED_ROOT) | $(MINIGZIP) > $(J3X3G_STAGED_RAMDISK)
	@echo -e ${CL_GRN}"----- Building raw boot image & signing with Samsung DHTB ------"${CL_RST}
	$(hide) $(MKBOOTIMG) --kernel $(INSTALLED_KERNEL_TARGET) --ramdisk $(J3X3G_STAGED_RAMDISK) $(J3X3G_MKBOOTIMG_ARGS) --output $@.raw
	$(hide) python3 $(J3X3G_DHTB_SIGNER) $@.raw $(J3X3G_DHTB_HEADER) $@ $(BOARD_BOOTIMAGE_PARTITION_SIZE)
	$(hide) rm -f $@.raw
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)
	@echo -e ${CL_CYN}"Made DHTB-signed v54 GPL boot image: $@"${CL_RST}

$(INSTALLED_RECOVERYIMAGE_TARGET): $(J3X3G_PREBUILT_RECOVERY)
	@echo -e ${CL_GRN}"----- Installing prebuilt DHTB TWRP recovery image ------"${CL_RST}
	$(hide) cp -f $(J3X3G_PREBUILT_RECOVERY) $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE),raw)
	$(hide) tar -C $(PRODUCT_OUT) -H ustar -c recovery.img > $(FLASH_IMAGE_TARGET)
	@echo -e ${CL_CYN}"Made Odin flashable recovery tar: ${FLASH_IMAGE_TARGET}"${CL_RST}
