#!/bin/bash -e

. ../../include/path.sh

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	rm -rf _build$ndk_suffix
	exit 0
else
	exit 255
fi

mkdir -p _build$ndk_suffix
cd _build$ndk_suffix

cpu=armv7-a
[[ "$ndk_triple" == "aarch64"* ]] && cpu=armv8-a
# 32-bit ARM: FFmpeg's ARMv5TE filter for MLP and TrueHD crashes on a damaged unit (block size 0), the C one
# does not. NEON stays on.
[[ "$ndk_triple" == "arm-"* || "$ndk_triple" == "armv7a"* ]] && cpu="armv7-a --disable-armv5te"
[[ "$ndk_triple" == "x86_64"* ]] && cpu=generic
[[ "$ndk_triple" == "i686"* ]] && cpu="i686 --disable-asm"

cpuflags=
[[ "$ndk_triple" == "arm"* ]] && cpuflags="$cpuflags -mfpu=neon -mcpu=cortex-a8"

args=(
	--target-os=android --enable-cross-compile
	--cross-prefix=$ndk_triple- --cc=$CC --pkg-config=pkg-config --nm=llvm-nm
	--arch=${ndk_triple%%-*} --cpu=$cpu
	--extra-cflags="-I$prefix_dir/include $cpuflags" --extra-ldflags="-L$prefix_dir/lib"

	--enable-{jni,mediacodec,mbedtls,libdav1d,libxml2} --disable-vulkan
	--disable-static --enable-shared --disable-gpl --enable-version3

	# disable unneeded parts
	--disable-{stripping,doc,programs}
	# to keep the build lean we disable some feature quite aggressively:
	# - devices: no practical use on Android
	--disable-{encoders,devices}
	# useful to taking screenshots
	--enable-encoder=mjpeg,png
	# Dolby Vision profile 7: without this filter mpv decodes the base layer only. With it, mpv 0.42 opens a
	# second hardware decoder for the 1080p enhancement layer, which MediaTek TV decoders refuse ("Could not
	# open codec"), and the enhancement layer cannot be shown through MediaCodec surface output anyway.
	--disable-bsf=dovi_split
)
../configure "${args[@]}"

make -j$cores
make DESTDIR="$prefix_dir" install
