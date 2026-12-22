# android_device_xiaomi_lake-pond

AOSP / LineageOS device tree for:
- **Redmi 14C 4G** (`lake` / `pond`)
- **POCO C75 4G** (`lake` / `pond`)
- **Redmi A3 Pro** (`lake` / `pond`)

(MediaTek MT6768, LineageOS 24.0 / Android 17 target, vendor SDK 35, GKI 6.6)

## Stock Firmware Source
- **Incremental:** `OS3.0.307.0.WGTMIXM`
- **Platform:** `mt6768`
- **Kernel:** `6.6.118-android15-8-ge56cf6b09cca-ab15511674-4k`
- **Kernel Repo:** [Faaaliskas/Lake-Pond_kernel_source](https://github.com/Faaaliskas/Lake-Pond_kernel_source)

## Structure
- `overlay/` — framework & Settings resource overlays (`DEVICE_PACKAGE_OVERLAYS`)
- `recovery/root/` — `init.recovery.mt6768.rc` & `system/etc/recovery.fstab`
- `rootdir/etc/` — stock `fstab.mt6768`, `ueventd.rc`, and 9 `init.*.rc` scripts
- `configs/audio/` — 8 stock audio XML configs
- `configs/media/` — 4 stock media codec/profile XML configs
- `configs/permissions/` — 41 stock hardware permission XMLs
- `configs/vintf/` — `manifest.xml`, `compatibility_matrix.xml`, and 50 VINTF fragments
- `sepolicy/vendor/` — vendor SELinux policy stubs (`file_contexts`)
- `extract-files.sh`, `setup-makefiles.sh`, `proprietary-files.txt` (449 entries incl. sensor libs & `vendor_dlkm` modules)

## Rated Reference Repositories
| Repository | Usage | What was referenced |
| :--- | :--- | :--- |
| [`LineageOS/android_device_xiaomi_gale`](https://github.com/LineageOS/android_device_xiaomi_gale) | Reference only | Standard LineageOS/AOSP layout for Xiaomi MT6768, CPU arch flags, AVB & dynamic partition conventions. |
| [`Mayuri-Chan/android_device_xiaomi_gale`](https://github.com/Mayuri-Chan/android_device_xiaomi_gale) | Reference only | MT6768 vendor/rootdir/prop layout conventions. |
| [`LineageOS/android_device_mediatek_sepolicy_vndr`](https://github.com/LineageOS/android_device_mediatek_sepolicy_vndr) | Reference only | Planned MediaTek vendor sepolicy structure. |
| [`android-kernels/xiaomi-dew-v-oss`](https://github.com/android-kernels/xiaomi-dew-v-oss) | Reference only | GKI 6.6 + Android 15 boot header v4 layout (`boot` + `init_boot` + `vendor_boot` + `dtbo`). |
