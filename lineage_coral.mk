#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Zip and version names carry the build time (lineage-24.0-YYYYMMDD_HHMMSS-...),
# so several builds on one day are told apart. Must be set before the inherit
# below: vendor/lineage/config/version.mk reads it. Same as crosshatch/sunfish.
LINEAGE_VERSION_APPEND_TIME_OF_DAY := true

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

#
# All components inherited here go to system image
#
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_system.mk)

# Enable mainline checking
PRODUCT_ENFORCE_ARTIFACT_PATH_REQUIREMENTS := relaxed

#
# All components inherited here go to system_ext image
#
$(call inherit-product, $(SRC_TARGET_DIR)/product/handheld_system_ext.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/telephony_system_ext.mk)

#
# All components inherited here go to product image
#
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_product.mk)

#
# All components inherited here go to vendor image
#
# TODO(b/136525499): move *_vendor.mk into the vendor makefile later
TARGET_SUPPORTS_OMX_SERVICE := false
$(call inherit-product, $(SRC_TARGET_DIR)/product/handheld_vendor.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/telephony_vendor.mk)

include device/google/coral/coral/device.mk

# Device identifier. This must come after all inclusions
PRODUCT_BRAND := google
PRODUCT_DEVICE := coral
PRODUCT_MANUFACTURER := Google
PRODUCT_MODEL := Pixel 4 XL
PRODUCT_NAME := lineage_coral

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="coral-user 13 TP1A.221005.002.B2 9382335 release-keys" \
    BuildFingerprint=google/coral/coral:13/TP1A.221005.002.B2/9382335:user/release-keys \
    DeviceProduct=coral

$(call inherit-product, vendor/google/coral/coral-vendor.mk)

# MindTheGapps (vendor/gapps), same switch as sunfish. CORAL_GAPPS picks the set:
#   full  (default) the whole MindTheGapps set
#   mini  MindTheGapps' reduced set (TARGET_IS_GROUPER): no SetupWizard,
#         GoogleRestore, Wellbeing, Velvet, Markup, Speech Services, TalkBack
#   none  no Google apps (e.g. CORAL_GAPPS=none m bacon)
CORAL_GAPPS ?= full
ifeq ($(filter full mini none,$(CORAL_GAPPS)),)
$(error CORAL_GAPPS=$(CORAL_GAPPS): use full, mini or none)
endif
ifneq ($(CORAL_GAPPS),none)
ifeq ($(CORAL_GAPPS),mini)
TARGET_IS_GROUPER := true
endif
$(call inherit-product, vendor/gapps/arm64/arm64-vendor.mk)
endif

# Motion Sense (Soli/Oslo): OsloFeedback, bridge, settings, SystemUI overlay.
# Must come after the device and vendor products. Country override: coral has
# no SIM and Oslo otherwise gates availability on the network country.
FLORAL_MOTION_COUNTRY_OVERRIDE := true
$(call inherit-product, vendor/hecker/floral/motionsense/motionsense.mk)
