# android_device_xiaomi_lake-pond

AOSP / LineageOS device tree for **Redmi 14C 4G (`lake` / `pond`)** (MediaTek MT6768, Android 15, GKI 6.6).

## Stock Firmware Source
- **Incremental:** `OS3.0.307.0.WGTMIXM`
- **Platform:** `mt6768`
- **Kernel:** `6.6.118-android15-8-ge56cf6b09cca-ab15511674-4k`
- **Kernel Repo:** [Faaaliskas/Lake-Pond_kernel_source](https://github.com/Faaaliskas/Lake-Pond_kernel_source)

## Copied Verbatim from Stock (`lake_stockk`)
- `rootdir/etc/fstab.mt6768` ← `/vendor/etc/fstab.mt6768`
- `rootdir/etc/ueventd.rc` ← `/vendor/etc/ueventd.rc`
- `rootdir/etc/init.*.rc` (9 files) ← `/vendor/etc/init/hw/`
- `configs/vintf/manifest.xml`, `compatibility_matrix.xml`, and `configs/vintf/manifest/*.xml` (50 fragments) ← `/vendor/etc/vintf/`
- `vendor.prop` ← hardware props from `/vendor/build.prop`
- `proprietary-files.txt` ← generated from stock `/vendor/lib64/hw/`, audio/media configs, and permissions
- Partition sizes in `BoardConfig.mk` ← `images/*.img` (`boot`, `init_boot`, `vendor_boot`, `dtbo`, `super`)

## Rated Reference Repositories
| Repository | Usage | What was referenced |
| :--- | :--- | :--- |
| [`LineageOS/android_device_xiaomi_gale`](https://github.com/LineageOS/android_device_xiaomi_gale) | Reference only | Standard LineageOS/AOSP layout for Xiaomi MT6768 (`Android.bp`, `Android.mk`, `AndroidProducts.mk`, `device.mk`, `lineage_lake.mk`), CPU arch flags (`armv8-2a` / `cortex-a75` + `cortex-a55`), AVB & dynamic partition conventions. No files copied. |
| [`Mayuri-Chan/android_device_xiaomi_gale`](https://github.com/Mayuri-Chan/android_device_xiaomi_gale) | Reference only | MT6768 vendor/rootdir/prop layout conventions. No files copied. |
| [`LineageOS/android_device_mediatek_sepolicy_vndr`](https://github.com/LineageOS/android_device_mediatek_sepolicy_vndr) | Reference only | Planned MediaTek vendor sepolicy structure (`sepolicy/vendor/`). No files copied. |
| [`android-kernels/xiaomi-dew-v-oss`](https://github.com/android-kernels/xiaomi-dew-v-oss) | Reference only | GKI 6.6 + Android 15 boot header v4 layout (`boot` + `init_boot` + `vendor_boot` + `dtbo`, `BOARD_USES_GENERIC_KERNEL_IMAGE := true`). No files copied directly into this device tree. |

## Next Steps
- Extract full vendor blobs using `extract-files.sh` into `vendor/xiaomi/lake`
- Add `sepolicy/vendor/` rules and `overlay/` resources
- Test recovery / ROM bringup on hardware
