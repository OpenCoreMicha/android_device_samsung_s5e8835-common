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
