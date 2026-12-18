#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from os import path

from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)
from extract_utils.tools import patchelf_version_path_map
from extract_utils.utils import run_cmd

namespace_imports = [
    'hardware/mainline/qcom',
]

# The mainline kernel has no /dev/ion. libion_dmaheap emulates the legacy
# ION ioctl ABI for blobs that open the device themselves, once their
# imports point at it.
ion_legacy_symbols = {
    '__open_2': 'ion_legacy_open_2',
    'ioctl': 'ion_legacy_ioctl',
    'open': 'ion_legacy_open',
}


def ion_legacy_impl(ctx, file, file_path, *args, tmp_dir=None, **kwargs):
    patchelf = patchelf_version_path_map['0_18']
    map_path = path.join(tmp_dir, 'ion_legacy.map')

    with open(map_path, 'w') as f:
        for old, new in ion_legacy_symbols.items():
            f.write(f'{old} {new}\n')

    run_cmd([patchelf, '--rename-dynamic-symbols', map_path, file_path])

    # libion_dmaheap does not define them with the LIBC version
    for new in ion_legacy_symbols.values():
        run_cmd([patchelf, '--clear-symbol-version', new, file_path])


def ion_legacy() -> blob_fixup:
    return blob_fixup().add_needed('libion_dmaheap.so').call(ion_legacy_impl)


blob_fixups: blob_fixups_user_type = {
    'vendor/lib64/libQSEEComAPI.so': ion_legacy(),
}  # fmt: skip

module = ExtractUtilsModule(
    'mi710-mainline',
    'xiaomi',
    blob_fixups=blob_fixups,
    namespace_imports=namespace_imports,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
