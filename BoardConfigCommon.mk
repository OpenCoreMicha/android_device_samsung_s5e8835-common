#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := cortex-a76

# Kernel
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_KERNEL_CONFIG := s5e8835_defconfig $(TARGET_DEVICE).config
TARGET_KERNEL_SOURCE := kernel/samsung/s5e8835

# Kernel - Build environment (Samsung build_kernel.sh; Kbuild reads TARGET_SOC,
# e.g. drivers/scsi/ufs includes drivers/scsi/ufs/$(TARGET_SOC))
TARGET_KERNEL_ADDITIONAL_FLAGS += \
    TARGET_SOC=$(TARGET_SOC) \
    PLATFORM_VERSION=13 \
    ANDROID_MAJOR_VERSION=t

# Kernel - Toolchain: AOSP clang r450784d, the compiler of the stock kernel.
# Fetch it once with device/samsung/s5e8835-common/scripts/fetch-kernel-clang.sh
TARGET_KERNEL_CLANG_PATH := $(abspath prebuilts/clang/kernel/linux-x86/clang-r450784d)
ifeq ($(wildcard $(TARGET_KERNEL_CLANG_PATH)/bin/clang),)
$(error Kernel clang r450784d not found in $(TARGET_KERNEL_CLANG_PATH); run device/samsung/s5e8835-common/scripts/fetch-kernel-clang.sh from the top of the source tree)
endif

# Kernel - Modules
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat device/samsung/$(TARGET_DEVICE)/configs/kernel/modules.load))
BOARD_RECOVERY_RAMDISK_KERNEL_MODULES_LOAD := $(BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD)
BOOT_KERNEL_MODULES := $(BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD)
RECOVERY_KERNEL_MODULES := $(BOARD_RECOVERY_RAMDISK_KERNEL_MODULES_LOAD)
BOARD_VENDOR_RAMDISK_FRAGMENTS := dlkm
BOARD_VENDOR_RAMDISK_FRAGMENT.dlkm.KERNEL_MODULE_DIRS := top
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(strip $(shell cat device/samsung/$(TARGET_DEVICE)/configs/kernel/modules.load.vendor_dlkm))

# Partitions
BOARD_USES_METADATA_PARTITION := true
BOARD_ROOT_EXTRA_FOLDERS := efs

# Partitions - AVB
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS := --flags 3
BOARD_AVB_RECOVERY_ALGORITHM := NONE
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 0
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

# Partitions - Dynamic
BOARD_GROUP_BASIC_PARTITION_LIST := system system_ext vendor vendor_dlkm product
BOARD_GROUP_BASIC_SIZE := 12813598720
BOARD_SUPER_PARTITION_SIZE := 12817793024
BOARD_SUPER_PARTITION_GROUPS := group_basic

# Partitions - Filesystem
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Partitions - GMS
-include vendor/lineage/config/BoardConfigReservedSize.mk

# Partitions - Kernel
BOARD_BOOTCONFIG := buildtime_bootconfig=enable
BOARD_BOOT_HEADER_VERSION := 4
# Base, page size, offsets and cmdline as in the stock X510XXSGEZI3 images:
#   vendor_boot (v4): page 4096, kernel 0x10008000, ramdisk 0x10000000, tags 0x10000000,
#                     dtb 0x11f00000, vendor cmdline "bootconfig loop.max_part=7"
#   recovery (v2):    page 4096, kernel 0x10008000, ramdisk 0x10000000, tags 0x10000000,
#                     dtb 0x10000000, cmdline "bootconfig buildtime_bootconfig=enable loop.max_part=7"
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_CMDLINE := loop.max_part=7
BOARD_KERNEL_PAGESIZE := 4096
BOARD_DTB_CFG := device/samsung/s5e8835-common/configs/kernel/dtb.cfg
BOARD_DTBO_CFG := device/samsung/$(TARGET_DEVICE)/configs/kernel/dtbo.cfg
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_MKBOOTIMG_ARGS := --header_version $(BOARD_BOOT_HEADER_VERSION) --kernel_offset 0x00008000 --ramdisk_offset 0x00000000 --tags_offset 0x00000000 --dtb_offset 0x01f00000
BOARD_INIT_BOOT_HEADER_VERSION := 4
# The make rule for init_boot.img only passes BOARD_MKBOOTIMG_INIT_ARGS to
# mkbootimg; without it the image gets header version 0 (stock: 4)
BOARD_MKBOOTIMG_INIT_ARGS := --header_version $(BOARD_INIT_BOOT_HEADER_VERSION)
BOARD_RAMDISK_USE_LZ4 := true

# Partitions - Recovery
BOARD_INCLUDE_RECOVERY_DTBO := true
BOARD_RECOVERY_MKBOOTIMG_ARGS := --header_version 2 --kernel_offset 0x00008000 --ramdisk_offset 0x00000000 --tags_offset 0x00000000 --dtb_offset 0x00000000 --cmdline "bootconfig buildtime_bootconfig=enable loop.max_part=7"
TARGET_RECOVERY_FSTAB_GENRULE := gen_fstab_s5e8835.recovery
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888

# Partitions - Size
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_CACHEIMAGE_PARTITION_SIZE := 419430400
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_FLASH_BLOCK_SIZE := 4096
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 100663296
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 33554432

# Platform
TARGET_BOARD_PLATFORM := erd8835
TARGET_BOOTLOADER_BOARD_NAME := s5e8835
TARGET_SOC := s5e8835

# Platform - Linaro
include hardware/samsung_slsi-linaro/config/BoardConfig8835.mk

# Releasetools - Extension
TARGET_RELEASETOOLS_EXTENSIONS := device/samsung/s5e8835-common/scripts/releasetools

# SELinux
BOARD_SEPOLICY_TEE_FLAVOR := teegris
BOARD_VENDOR_SEPOLICY_DIRS += device/samsung/s5e8835-common/sepolicy/vendor
include device/samsung_slsi/sepolicy/sepolicy.mk

# Wi-Fi
BOARD_WLAN_DEVICE := slsi
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := //hardware/samsung_slsi/scsc_wifibt/wpa_supplicant_lib:lib_driver_cmd_slsi
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := //hardware/samsung_slsi/scsc_wifibt/wpa_supplicant_lib:lib_driver_cmd_slsi
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WPA_SUPPLICANT_VERSION := VER_0_8_X
