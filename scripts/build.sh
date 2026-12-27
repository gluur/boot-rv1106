#!/bin/bash
# build.sh: builds the first stage (SPL) and U-Boot for the RV1106.
# WORK: build folder. In it: uboot/src, the source named in README.md.
# ENV: the file that sets PATH and T (folder with the host libraries); default: scripts/env.sh of `linux-rv1106` beside this repository.
# Result in $WORK/uboot/result.
set -euo pipefail
WORK=${WORK:?set WORK to the build folder}; R=$(cd "$(dirname "$0")/.." && pwd)
set +u; . "${ENV:-$R/../linux-rv1106/scripts/env.sh}"; set -u
cd "$WORK/uboot"
U=$PWD/src/sysdrv/source/uboot/u-boot
grep -q "Gluur starts" "$U/include/configs/evb_rv1106.h" || patch -d "$U" -p1 <"$R/patches/0001-start-from-a-normal-card.patch"
mk() { nice make -C "$U" O="$PWD/out" ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- CC="arm-linux-gnueabihf-gcc -mfloat-abi=soft" \
    HOSTCFLAGS="-I$T/include -O2 -fcommon -w" HOSTLDFLAGS="-L$T/lib/x86_64-linux-gnu" KCFLAGS="-Wno-error -w" "$@"; }
export SOURCE_DATE_EPOCH=0
rm -rf out result; mkdir -p result
mk luckfox_rv1106_uboot_defconfig >/dev/null 2>&1
cat "$R/config/gluur.config" >>out/.config
mk olddefconfig >/dev/null 2>&1
# Every line of ours must have survived.
grep -E '^(CONFIG|# CONFIG)' "$R/config/gluur.config" | while read -r l; do
    grep -qxF -- "$l" out/.config || { n=$(echo "$l" | grep -o 'CONFIG_[A-Z0-9_]*'); case $l in "#"*) ! grep -q "^$n=" out/.config || echo "NOT TAKEN: $l";; *) echo "NOT TAKEN: $l";; esac; }
done
mk -j8 all >log.txt 2>&1 || { grep -nE "rror|\*\*\*|undefined" log.txt | head -20; exit 1; }
[ "$(stat -c %s out/spl/u-boot-spl.bin)" -le $((0x28000)) ] || { echo "the first stage is larger than 160 KiB"; exit 1; }
cp out/u-boot-nodtb.bin out/u-boot.dtb result/; cp out/spl/u-boot-spl.bin result/spl.bin
cp "$R/config/u-boot.its" result/
(cd result && PATH=$PWD/../out/scripts/dtc:$PATH ../out/tools/mkimage -f u-boot.its -E u-boot.itb >/dev/null && rm u-boot.its)
ls -l result
