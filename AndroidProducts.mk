#
# Copyright (C) 2024 The Android Open Source Project
# Copyright (C) 2024 The TWRP Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/omni_a35x.mk \
    $(LOCAL_DIR)/twrp_a35x.mk

COMMON_LUNCH_CHOICES := \
    omni_a35x-eng \
    omni_a35x-user \
    twrp_a35x-eng
