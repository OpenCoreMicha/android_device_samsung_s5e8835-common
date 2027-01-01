#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#


from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)


namespace_imports = [
    'device/samsung/s5e8835-common',
    'hardware/samsung',
    'hardware/samsung_slsi-linaro/exynos',
    'hardware/samsung_slsi-linaro/graphics',
]

blob_fixups: blob_fixups_user_type = {
    # GNSS: gps.sh only selects a debug gps.cfg when Samsung silent logging is on;
    # start gpsd with the normal config directly and drop the logging triggers
    'vendor/etc/init/init.gps.rc': blob_fixup()
        .regex_replace(r'\n.*:[\s\S]*', '\n')
        .regex_replace('/vendor/bin/hw/gps.sh', '/vendor/bin/hw/gpsd -c /vendor/etc/gnss/gps.cfg'),
    # Security - Keymint: stock service and libraries link the Android 13 BoringSSL.
    # The stock keymint-V2-ndk still held IRemotelyProvisionedComponent; it is in
    # the separate rkp module now, v2 (same AIDL hash 207c9f21... as keymint v2)
    'vendor/bin/hw/android.hardware.security.keymint-service.samsung': blob_fixup()
        .replace_needed('libcrypto.so', 'libcrypto-v33.so')
        .add_needed('android.hardware.security.rkp-V2-ndk.so'),
    # The libraries also import the pre-template android::base::Trim(const std::string&)
    'vendor/lib64/libskeymint10device.so': blob_fixup()
        .replace_needed('libcrypto.so', 'libcrypto-v33.so')
        .add_needed('android.hardware.security.rkp-V2-ndk.so')
        .add_needed('libbase_shim.so'),
    'vendor/lib64/libskeymint_cli.so': blob_fixup()
        .replace_needed('libcrypto.so', 'libcrypto-v33.so')
        .add_needed('libbase_shim.so'),
    'vendor/etc/init/android.hardware.security.keymint-service.samsung.rc': blob_fixup()
        .regex_replace('/vendor/bin/hw/android.hardware.security.keymint-service\n',
                       '/vendor/bin/hw/android.hardware.security.keymint-service.samsung\n'),
    # Camera - Dependencies - ENN: libOpenCL is only a symlink to libGLES_mali here
    'vendor/lib64/libenn_user_driver_gpu_lib.so': blob_fixup()
        .replace_needed('libOpenCL.so', 'libGLES_mali.so'),
    # Sensors: libhidltransport is an empty stub on current Android
    (
        'vendor/lib64/sensors.inputvirtual.so',
        'vendor/lib64/sensors.sensorhub.so',
    ): blob_fixup()
        .remove_needed('libhidltransport.so'),
}  # fmt: skip

module = ExtractUtilsModule(
    's5e8835-common',
    'samsung',
    namespace_imports=namespace_imports,
    blob_fixups=blob_fixups,
    lib_fixups={
        # Security - TEEGRIS
        'libuuid': lambda lib, *_: f'{lib}.vendor'
    },
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
