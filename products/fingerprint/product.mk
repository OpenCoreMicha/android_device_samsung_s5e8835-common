#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Fingerprint (non-UDFPS, e.g. side-mounted sensors)
PRODUCT_PACKAGES += android.hardware.biometrics.fingerprint-service.samsung

# Fingerprint - Init
PRODUCT_PACKAGES += init.fingerprint.rc

# Permissions
PRODUCT_PACKAGES += android.hardware.fingerprint.prebuilt.xml
