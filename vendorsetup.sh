#
# Copyright (C) 2024 The Android Open Source Project
# Copyright (C) 2024 The TWRP Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# For building with minimal manifest
export ALLOW_MISSING_DEPENDENCIES=true

# SHRP product
add_lunch_combo omni_a35x-eng
add_lunch_combo omni_a35x-user

# AERA product
add_lunch_combo twrp_a35x-eng
