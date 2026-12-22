#!/usr/bin/env bash
# Full LineageOS build script for Redmi 14C 4G / POCO C75 4G / Redmi A3 Pro (lake / pond)
# Usage:
#   ./build_rom.sh                # builds bacon (full zip)
#   ./build_rom.sh superimage     # builds super.img
#   ./build_rom.sh vendorbootimage
#
# Run inside a dedicated work dir on a build server (recommended: 300+ GB NVMe, 32+ GB RAM).
# Does NOT run `make clean` by default (safe for incremental builds / Crave rules).

set -euo pipefail

BRANCH="${LINEAGE_BRANCH:-lineage-22.1}"
BUILD_TYPE="${BUILD_TYPE:-userdebug}"
TARGET="${1:-bacon}"
WORKDIR="${WORKDIR:-$PWD/lineage-lake}"
JOBS="${JOBS:-$(nproc)}"

echo "=== LineageOS build for lake/pond ==="
echo "Branch : $BRANCH"
echo "Target : $TARGET ($BUILD_TYPE)"
echo "Workdir: $WORKDIR"
echo "Jobs   : $JOBS"

mkdir -p "$WORKDIR"

# 1. Build dependencies (skip if non-sudo environment like Crave)
if command -v sudo >/dev/null 2>&1 && command -v apt-get >/dev/null 2>&1; then
    echo "=== Checking build dependencies ==="
    sudo apt-get update -y
    sudo apt-get install -y --no-install-recommends \
        bc bison build-essential ccache curl flex g++-multilib gcc-multilib \
        git git-lfs gnupg gperf imagemagick lib32readline-dev lib32z1-dev \
        libelf-dev liblz4-tool libncurses-dev libssl-dev libxml2 \
        libxml2-utils lzop pngcrush python3 python-is-python3 rsync \
        schedtool squashfs-tools xsltproc zip zlib1g-dev
fi

# 2. Setup repo tool
if ! command -v repo >/dev/null 2>&1; then
    mkdir -p "$HOME/bin"
    curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
    chmod a+x "$HOME/bin/repo"
    export PATH="$HOME/bin:$PATH"
fi

# 3. Configure ccache
export USE_CCACHE=1
export CCACHE_EXEC="$(command -v ccache || true)"
if [ -n "$CCACHE_EXEC" ]; then
    ccache -M 50G || true
fi

cd "$WORKDIR"

# 4. Init & sync LineageOS (skip init if already initialized)
if [ ! -d ".repo" ]; then
    repo init -u https://github.com/LineageOS/android.git -b "$BRANCH" --git-lfs --depth=1
fi
repo sync -c -j"$JOBS" --force-sync --no-clone-bundle --no-tags

# 5. Clone/update lake/pond device, vendor, and kernel builder repos
sync_repo() {
    local url="$1"
    local dest="$2"
    if [ -d "$dest/.git" ]; then
        git -C "$dest" pull --ff-only || true
    else
        git clone --depth=1 "$url" "$dest"
    fi
}

sync_repo "https://github.com/Faaaliskas/android_device_xiaomi_lake-pond.git" "device/xiaomi/lake"
sync_repo "https://github.com/Faaaliskas/android_vendor_xiaomi_lake-pond.git" "vendor/xiaomi/lake"
sync_repo "https://github.com/Faaaliskas/android_kernel_xiaomi_lake-pond.git" "kernel/xiaomi/lake-builder"

# 6. Populate FULL Android 15 GKI 6.6 kernel source + stock config + ABI lists + patches
if [ ! -d "kernel/xiaomi/lake/.git" ]; then
    git clone --depth=1 -b android15-6.6 https://android.googlesource.com/kernel/common.git "kernel/xiaomi/lake"
fi
python3 "kernel/xiaomi/lake-builder/patches/apply_patches.py" "kernel/xiaomi/lake"
cp "kernel/xiaomi/lake-builder/configs/abi_gki_aarch64_xiaomi" "kernel/xiaomi/lake/android/abi_gki_aarch64_xiaomi"
cp "kernel/xiaomi/lake-builder/configs/abi_gki_aarch64_mtk" "kernel/xiaomi/lake/android/abi_gki_aarch64_mtk"
cp "kernel/xiaomi/lake-builder/configs/lake_stock.config" "kernel/xiaomi/lake/arch/arm64/configs/lake_defconfig"
sed -i 's/^CONFIG_TRIM_UNUSED_KSYMS=y/# CONFIG_TRIM_UNUSED_KSYMS is not set/' "kernel/xiaomi/lake/arch/arm64/configs/lake_defconfig"
sed -i 's/^CONFIG_MODULE_SIG_FORCE=y/# CONFIG_MODULE_SIG_FORCE is not set/' "kernel/xiaomi/lake/arch/arm64/configs/lake_defconfig"
sed -i 's/^CONFIG_MODULE_SIG_ALL=y/# CONFIG_MODULE_SIG_ALL is not set/' "kernel/xiaomi/lake/arch/arm64/configs/lake_defconfig"

# 7. Build!
set +u
source build/envsetup.sh
lunch "lineage_lake-${BUILD_TYPE}"
mka -j"$JOBS" "$TARGET"
set -u

echo "=== DONE! Output files: ==="
ls -lh "out/target/product/lake/"*.img "out/target/product/lake/"lineage-*.zip 2>/dev/null || true
