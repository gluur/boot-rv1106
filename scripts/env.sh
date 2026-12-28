# Source this with WORK set. The compiler is in $WORK/cross-arm (Debian's GCC 14 for armhf, unpacked), flex, bison, bc and m4 in $WORK/kernel/tools.
T=${WORK:?set WORK to the build folder}/kernel/tools/usr; X=$WORK/cross-arm/root/usr
export PATH=$WORK/kernel/bin:$T/bin:$X/bin:$PATH
export LD_LIBRARY_PATH=$T/lib/x86_64-linux-gnu:$X/lib/x86_64-linux-gnu
export BISON_PKGDATADIR=$T/share/bison M4=$T/bin/m4
