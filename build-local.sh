#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${BUILD_DIR:-${PROJECT_DIR}/.build}"
SOURCE_DIR="${BUILD_DIR}/immortalwrt"
OPENCLASH_COMMIT="dd9af916fa16a91335f79b8fb7abb48adde9fa24"
REPO_COMMIT="f684e4f47e97713b1af6424ffcdea0d75c413cf0"

if [ -e "${SOURCE_DIR}" ]; then
  echo "Build directory already exists: ${SOURCE_DIR}"
  echo "Set BUILD_DIR to another directory or remove the previous build directory before retrying."
  exit 1
fi

mkdir -p "${BUILD_DIR}"
git clone https://github.com/padavanonly/immortalwrt.git "${SOURCE_DIR}"
git -C "${SOURCE_DIR}" checkout --detach "${REPO_COMMIT}"
test "$(git -C "${SOURCE_DIR}" rev-parse HEAD)" = "${REPO_COMMIT}"

cp "${PROJECT_DIR}/seeds/k2p.seed" "${SOURCE_DIR}/.config"
export OPENCLASH_COMMIT
cd "${SOURCE_DIR}"
"${PROJECT_DIR}/diy/ramips_mt7621/phicomm_k2p/diy-before-feeds.sh"
./scripts/feeds update -a
./scripts/feeds install -a -f
mkdir -p "${SOURCE_DIR}/files"
cp -R "${PROJECT_DIR}/files/." "${SOURCE_DIR}/files/"
"${PROJECT_DIR}/diy/ramips_mt7621/phicomm_k2p/diy-after-feeds.sh"

make defconfig
make download -j"$(nproc)"
make -j"$(nproc)"

mapfile -d '' images < <(find bin/targets -type f -name '*phicomm_k2p*.bin' -print0)
if [ "${#images[@]}" -eq 0 ]; then
  echo "No K2P firmware image was generated."
  exit 1
fi

max_bytes=$((15 * 1024 * 1024))
for image in "${images[@]}"; do
  size=$(stat -c '%s' "${image}")
  if [ "${size}" -ge "${max_bytes}" ]; then
    echo "K2P image exceeds the 15 MiB safety limit: ${image} (${size} bytes)"
    exit 1
  fi
  sha256sum "${image}"
done

echo "Firmware files:"
printf '%s\n' "${images[@]}"
