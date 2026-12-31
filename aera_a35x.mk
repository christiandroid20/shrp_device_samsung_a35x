#
# SPDX-License-Identifier: Apache-2.0
#
# AERA Recovery configuration for Samsung Galaxy A35 5G (SM-A356E).
# This is a compile bring-up profile; hardware/decryption support remains
# subject to validation against the installed A356EXXU4BYDC firmware.

AERA_MAINTAINER := Christy Vela
AERA_DEVICE_MODEL := Samsung Galaxy A35 5G
AERA_DEVICE_VERSION := A35_U4_A15
AERA_BUILD_TYPE := Alpha
AERA_BUILD_STATUS := Unofficial

# Native AERA UI
AERA_THEME := portrait_hdpi
AERA_UI_ADAPTIVE_RESOLUTION := true
AERA_DEFAULT_LANGUAGE := en
AERA_EXTRA_LANGUAGES := true

# Recovery features
AERA_INCLUDE_CRYPTO := true
AERA_INCLUDE_FASTBOOTD := true
AERA_INCLUDE_LPDUMP := true
AERA_INCLUDE_LPTOOLS := true
AERA_INCLUDE_REPACKTOOLS := true
AERA_INCLUDE_RESETPROP := true
AERA_INCLUDE_LIBRESETPROP := true
AERA_INCLUDE_LOGCAT := true
AERA_EXCLUDE_APEX := true
AERA_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true

# Enable recovery logging for first bring-up diagnostics.
TARGET_USES_LOGD := true

# Do not enable Qualcomm-specific FBE flags, vendor GPU flags, WLAN,
# fingerprint, or vendor_boot recovery options on this Exynos device until
# matching A356E firmware evidence and runtime tests exist.
