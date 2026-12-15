#
# SPDX-FileCopyrightText: 2016 The Android Open-Source Project
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_COMMON_PATH := device/google/coral

# Includes
include build/make/target/board/BoardConfigMainlineCommon.mk
include build/make/target/board/BoardConfigPixelCommon.mk

# A/B
AB_OTA_UPDATER := true

AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    product \
    system \
    system_ext \
    vbmeta \
    vbmeta_system \
    vendor

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a76

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a76

# Assertations
TARGET_BOARD_INFO_FILE := $(DEVICE_COMMON_PATH)/board-info.txt

# CHRE
CHRE_DAEMON_LPMA_ENABLED := true

# Filesystem
TARGET_FS_CONFIG_GEN := $(DEVICE_COMMON_PATH)/config.fs

# HIDL
DEVICE_MANIFEST_FILE := $(DEVICE_COMMON_PATH)/manifest.xml
DEVICE_MATRIX_FILE := $(DEVICE_COMMON_PATH)/compatibility_matrix.xml
DEVICE_PRODUCT_COMPATIBILITY_MATRIX_FILE := $(DEVICE_COMMON_PATH)/device_framework_matrix_product.xml

# Kernel
BOARD_BOOT_HEADER_VERSION := 2
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_BASE        := 0x00000000
BOARD_KERNEL_CMDLINE += \
    console=ttyMSM0,115200n8 androidboot.console=ttyMSM0 printk.devkmsg=on \
    msm_rtb.filter=0x237 ehci-hcd.park=3 service_locator.enable=1 androidboot.memcg=1 \
    cgroup.memory=nokmem usbcore.autosuspend=7 androidboot.usbcontroller=a600000.dwc3 swiotlb=2048 \
    androidboot.boot_devices=soc/1d84000.ufshc loop.max_part=7 loop.hw_queue_depth=31 \
    cgroup_disable=pressure
BOARD_KERNEL_IMAGE_NAME := Image.lz4
BOARD_KERNEL_PAGESIZE    := 4096
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
TARGET_NEEDS_DTBOIMAGE := true
include $(DEVICE_COMMON_PATH)/coral-kernel.mk
ifeq ($(CORAL_KERNEL),4.19)
TARGET_KERNEL_SOURCE := $(CORAL_KERNEL_SOURCE)
TARGET_KERNEL_CONFIG := vendor/sm8150-perf_defconfig vendor/floral.config
# Same toolchain setup as crosshatch's msm-4.19 build: kernel Clang r614150,
# ld.lld for the LTO link, no LLVM_IAS.
TARGET_KERNEL_CLANG_VERSION := r614150
TARGET_KERNEL_CLANG_PATH := $(abspath .)/prebuilts/clang/kernel/$(HOST_PREBUILT_TAG)/clang-$(TARGET_KERNEL_CLANG_VERSION)
TARGET_KERNEL_LLVM_BINUTILS := false
TARGET_KERNEL_ADDITIONAL_FLAGS := \
    LD=$(TARGET_KERNEL_CLANG_PATH)/bin/ld.lld \
    DTC_OVERLAY_TEST_EXT=$(abspath .)/prebuilts/misc/linux-x86/libufdt/ufdt_apply_overlay \
    KSU_VERSION_TAG_OVERRIDE=v3.4.1
# Userspace (and the vendor blobs) stay on the msm-4.14 UAPI headers.
TARGET_KERNEL_HEADERS_SOURCE := kernel/google/msm-4.14
# boot.img: the one floral base dtb. dtbo.img: every board overlay, as the
# 4.14 kernel's own dtbo.img (no board ids: the bootloader matches them by
# their msm-id/board-id properties).
TARGET_DTB_LIST_WILDCARD := google/sm8150-v2-floral
BOARD_KERNEL_SEPARATED_DTBO := true
else
TARGET_KERNEL_SOURCE := kernel/google/msm-4.14
TARGET_KERNEL_CONFIG := floral_defconfig
endif

# Partitions
-include vendor/lineage/config/BoardConfigReservedSize.mk
# GApps and the preinstalled apps are baked in (lineage_coral.mk, preinstall.mk),
# so nothing gets flashed into these images later: no reserve. With LineageOS'
# 1.19GB product reserve the four images sum to 5.94GB against the hard 4.88GB
# BOARD_SUPER_PARTITION_SIZE / 2 ceiling. Same as sunfish.
BOARD_SYSTEMIMAGE_PARTITION_RESERVED_SIZE := 0
BOARD_PRODUCTIMAGE_PARTITION_RESERVED_SIZE := 0
BOARD_SYSTEM_EXTIMAGE_PARTITION_RESERVED_SIZE := 0
BOARD_VENDORIMAGE_PARTITION_RESERVED_SIZE := 0
BOARD_BOOTIMAGE_PARTITION_SIZE := 0x04000000
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_GOOGLE_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    product \
    system \
    system_ext \
    vendor
# EROFS for the four logical partitions (as sunfish): with ext4 and baked-in
# GApps they sum to ~5.37GB against the hard BOARD_SUPER_PARTITION_SIZE / 2
# ceiling. Both floral kernels mount erofs (msm-4.14 f7938c81, msm-4.19
# sm8150-perf_defconfig).
BOARD_EROFS_PCLUSTER_SIZE := 16384
BOARD_GOOGLE_DYNAMIC_PARTITIONS_SIZE := 4873781248 # BOARD_SUPER_PARTITION_SIZE / 2 - 4MB
BOARD_PERSISTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PERSISTIMAGE_PARTITION_SIZE := 33554432
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ROOT_EXTRA_SYMLINKS := /mnt/vendor/persist:/persist
BOARD_SUPER_PARTITION_ERROR_LIMIT := 9651093504 # BOARD_SUPER_PARTITON_SIZE - 100MB
BOARD_SUPER_PARTITION_GROUPS := google_dynamic_partitions
BOARD_SUPER_PARTITION_SIZE := 9755951104
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_USES_METADATA_PARTITION := true
BOARD_USES_RECOVERY_AS_BOOT := true
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_USERIMAGES_USE_F2FS := true
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
# make_f2fs features for userdata.img (f2fs compression on /data, see fstab)
BOARD_USERDATAIMAGE_FILE_SYSTEM_COMPRESS := extra_attr,compression,inode_checksum,sb_checksum

# Platform
TARGET_BOARD_PLATFORM := msmnile

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_COMMON_PATH)/init/fstab.hardware
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_UI_LIB := \
    //hardware/google/pixel/recovery:librecovery_ui_pixel \
    libfstab
TARGET_RECOVERY_WIPE := $(DEVICE_COMMON_PATH)/init/recovery.wipe

# SELinux
include $(DEVICE_COMMON_PATH)/sepolicy/coral-sepolicy.mk

# Sound Trigger
BOARD_SUPPORTS_SOUND_TRIGGER := true

# Testing related defines
BOARD_PERFSETUP_SCRIPT := platform_testing/scripts/perf-setup/c2f2-setup.sh

# Verified Boot
ifneq (,$(AVB_CUSTOM_KEY_PATH))
BOARD_AVB_ALGORITHM := $(AVB_CUSTOM_ALGORITHM)
BOARD_AVB_KEY_PATH := $(AVB_CUSTOM_KEY_PATH)
else
AVB_CUSTOM_ALGORITHM := SHA256_RSA2048
AVB_CUSTOM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
endif

ifneq ($(WITH_AVB),true)
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
endif

BOARD_AVB_VBMETA_SYSTEM := system system_ext product
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := $(AVB_CUSTOM_ALGORITHM)
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := $(AVB_CUSTOM_KEY_PATH)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 1

# Wi-Fi
BOARD_WLAN_DEVICE := qcwcn # Ignored alphabetization, as other flags use it
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_DRIVER_DEFAULT := qca_cld3
WIFI_HIDL_FEATURE_AWARE := true
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WPA_SUPPLICANT_VERSION := VER_0_8_X

# Preinstalled apps (preinstall.mk), as sunfish's BoardConfigLineage.mk.
# prebuilts/extra-apps is untracked local content; skip its sepolicy when a
# freshly synced tree does not have it. Its file_contexts labels /product/app,
# so it belongs to the product policy (A17 Treble labeling rejects vendor
# file_contexts that label platform partitions).
ifneq ($(wildcard device/google/coral/prebuilts/extra-apps/sepolicy/file_contexts),)
PRODUCT_PRIVATE_SEPOLICY_DIRS += device/google/coral/prebuilts/extra-apps/sepolicy
endif

# libksud.so/ksud are ELF files shipped via PRODUCT_COPY_FILES (preinstall.mk);
# board-scoped, ignored when set from a product .mk.
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# PRODUCT_COPY_FILES copies with plain cp and drops +x; the manager execs
# libksud.so directly, so force the bit with a stamp (same condition as the
# libksud.so copy in preinstall.mk: only when KernelSUNext ships).
CORAL_KSU_APP := $(wildcard device/google/coral/prebuilts/extra-apps/prebuilt/KernelSUNext.apk)
ifeq ($(CORAL_RELEASE)$(or $(CORAL_RELEASE_TRANSITION),1),10)
ifeq ($(filter KernelSUNext,$(shell sed -e 's/#.*//' device/google/coral/release.txt 2>/dev/null)),)
CORAL_KSU_APP :=
endif
endif
ifneq ($(CORAL_KSU_APP),)
libksud_chmod_stamp := $(OUT_DIR)/libksud_chmod.stamp
$(libksud_chmod_stamp): $(PRODUCT_OUT)/$(TARGET_COPY_OUT_PRODUCT)/app/KernelSUNext/lib/arm64/libksud.so
	chmod 755 $<
	touch $@
endif
droidcore: $(libksud_chmod_stamp)
