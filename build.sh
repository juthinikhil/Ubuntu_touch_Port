#!/bin/bash
set -xe

HERE="$(cd "$(dirname "$0")" && pwd)"

BUILD_DIR=workdir
args=("$@")
for ((i = 0; i < ${#args[@]}; i++)); do
    [ "${args[i]}" = "-b" ] && BUILD_DIR="${args[i + 1]}"
done

[ -d "$HERE/build" ] || git clone https://gitlab.com/ubports/porting/community-ports/halium-generic-adaptation-build-tools "$HERE/build"

# Stage host mkdtimg shim (needed by msm-4.9 arch/arm64/boot/Makefile)
mkdir -p "$HERE/$BUILD_DIR/downloads/.portbin"
DL="$(cd "$HERE/$BUILD_DIR/downloads" && pwd)"
[ -d "$DL/libufdt" ] || git clone --depth=1 -b android12L-gsi https://android.googlesource.com/platform/system/libufdt "$DL/libufdt"

PORTBIN="$DL/.portbin"
printf '#!/bin/sh\nexec python3 "%s/libufdt/utils/src/mkdtboimg.py" "$@"\n' "$DL" > "$PORTBIN/mkdtimg"
chmod +x "$PORTBIN/mkdtimg"
export PATH="$PORTBIN:$PATH"

exec "$HERE/build/build.sh" "$@"
