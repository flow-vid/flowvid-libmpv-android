#!/bin/bash -e

. ./include/depinfo.sh

[ -z "$IN_CI" ] && IN_CI=0
[ -z "$WGET" ] && WGET=wget
# A source server that is briefly unavailable (503) gets another try instead of failing the build.
WGET="$WGET --tries=6 --waitretry=20 --retry-on-http-error=429,500,502,503,504"

mkdir -p deps && cd deps

# mbedtls
if [ ! -d mbedtls ]; then
	mkdir mbedtls
	$WGET https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-$v_mbedtls/mbedtls-$v_mbedtls.tar.bz2 -O - | \
		tar -xj -C mbedtls --strip-components=1
fi

# libxml2 (GNOME's download server: gitlab.gnome.org refuses archive downloads when busy)
if [ ! -d libxml2 ]; then
	mkdir libxml2
	$WGET https://download.gnome.org/sources/libxml2/${v_libxml2%.*}/libxml2-$v_libxml2.tar.xz -O - | \
		tar -xJ -C libxml2 --strip-components=1
fi

# dav1d
# dav1d — PINNED to a release tag (was unpinned master, so every build could differ)
[ ! -d dav1d ] && git clone --depth 1 --branch $v_dav1d https://github.com/videolan/dav1d

# ffmpeg — ALWAYS pin to the release tag (was only pinned when IN_CI=1; our build pulled master).
if [ ! -d ffmpeg ]; then
    git clone --branch $v_ci_ffmpeg --depth 1 https://github.com/FFmpeg/FFmpeg ffmpeg
fi

# freetype2
[ ! -d freetype2 ] && git clone --depth 1 --recurse-submodules https://gitlab.freedesktop.org/freetype/freetype.git freetype2 -b VER-${v_freetype//./-}

# fribidi
if [ ! -d fribidi ]; then
	mkdir fribidi
	$WGET https://github.com/fribidi/fribidi/releases/download/v$v_fribidi/fribidi-$v_fribidi.tar.xz -O - | \
		tar -xJ -C fribidi --strip-components=1
fi

# harfbuzz
if [ ! -d harfbuzz ]; then
	mkdir harfbuzz
	$WGET https://github.com/harfbuzz/harfbuzz/releases/download/$v_harfbuzz/harfbuzz-$v_harfbuzz.tar.xz -O - | \
		tar -xJ -C harfbuzz --strip-components=1
fi

# unibreak
if [ ! -d unibreak ]; then
	mkdir unibreak
	$WGET https://github.com/adah1972/libunibreak/releases/download/libunibreak_${v_unibreak//./_}/libunibreak-${v_unibreak}.tar.gz -O - | \
		tar -xz -C unibreak --strip-components=1
fi

# libass — PINNED to a 0.17.x release (master pulled ahead of stable mpv 0.41.0 → broke Android rendering).
# 0.17.5 is a patch release on the same branch: two out-of-bounds fixes, no API change.
[ ! -d libass ] && git clone --depth 1 --branch $v_libass https://github.com/libass/libass

# lua
if [ ! -d lua ]; then
	mkdir lua
	$WGET https://www.lua.org/ftp/lua-$v_lua.tar.gz -O - | \
		tar -xz -C lua --strip-components=1
fi

# libplacebo — PINNED to a release tag (master broke ABI once). v7.387.0 (2026-10-25) adds 24 API functions and
# removes none. It is also the minimum mpv 0.42.0's meson requires.
[ ! -d libplacebo ] && git clone --depth 1 --recursive --branch $v_libplacebo https://github.com/haasn/libplacebo

# mpv — PINNED to a stable release tag (master HEAD was unstable on some Android devices).
[ ! -d mpv ] && git clone --depth 1 --branch $v_mpv https://github.com/mpv-player/mpv

cd ..
