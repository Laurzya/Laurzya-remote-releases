#!/bin/bash
# FreeRDP (client SDL) pour Mac, compilé sans modification depuis les sources officielles, pour Intel et Apple Silicon
# (macOS 12 et plus). Tout est réuni dans un seul programme, qui n'utilise que les bibliothèques de macOS.
# Sans H.264 ni AAC (brevets), sans redirection USB.      usage : construire.sh <dossier de travail>
set -euo pipefail
W="$1"; mkdir -p "$W/src" "$W/out/licences" "$W/i"; W=$(cd "$W" && pwd); I="$W/i"
export MACOSX_DEPLOYMENT_TARGET=12.0
get() { # dossier adresse étiquette commit
  git -c advice.detachedHead=false clone -q --depth 1 --recurse-submodules --shallow-submodules -b "$3" "https://github.com/$2" "$W/src/$1"
  [ "$(git -C "$W/src/$1" rev-parse HEAD)" = "$4" ] || { echo "commit inattendu pour $1"; exit 1; }
  for l in LICENSE LICENSE.txt COPYING COPYING.BSD-3-Clause COPYING.Apache-2.0 NOTICE; do [ -f "$W/src/$1/$l" ] && cp "$W/src/$1/$l" "$W/out/licences/$1-$l"; done
  echo "$1 $3 https://github.com/$2 $4" >> "$W/out/licences/SOURCES.txt"
}
get openssl openssl/openssl openssl-3.5.10 938b2b47eb2a7c2d12fd0f23aa14b560249883ca
get uriparser uriparser/uriparser uriparser-1.0.2 9b2bed92f5deecf740819f9bf27724bee2fe9c12
get json-c json-c/json-c json-c-0.18-20240915 41a55cfcedb54d9c1874f2f0eb07b504091d7e37
get opus xiph/opus v1.6 a8b13e40d751c7b40833b94fc9437c5c3439da89
get SDL libsdl-org/SDL release-3.2.28 7f3ae3d57459e59943a4ecfefc8f6277ec6bf540
get SDL_ttf libsdl-org/SDL_ttf release-3.2.2 a1ce3670aec736ecbf0936c43f2f0cc53aa61e5b
get freerdp FreeRDP/FreeRDP 3.35.0 61927fa6a2a2176434cf9135bb70a0081da05e48
for d in freetype harfbuzz; do for l in LICENSE.TXT docs/FTL.TXT COPYING; do [ -f "$W/src/SDL_ttf/external/$d/$l" ] && cp "$W/src/SDL_ttf/external/$d/$l" "$W/out/licences/$d-$(basename $l)"; done; done

mk() { # dossier options cmake…
  local d=$1; shift
  echo "== $d"
  { cmake -GNinja -S "$W/src/$d" -B "$W/b-$d" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    "-DCMAKE_OSX_ARCHITECTURES=arm64;x86_64" -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0 -DCMAKE_INSTALL_PREFIX="$I" -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_PREFIX_PATH="$I" "-DCMAKE_IGNORE_PREFIX_PATH=/opt/homebrew;/usr/local;/opt/local" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 "$@" \
    && cmake --build "$W/b-$d" && cmake --install "$W/b-$d"; } > "$W/$d.log" 2>&1 || { grep -nE "error|Error" "$W/$d.log" | head -30; tail -40 "$W/$d.log"; exit 1; }
}
export PKG_CONFIG_LIBDIR="$I/lib/pkgconfig"

echo "== openssl"
for A in arm64 x86_64; do
  mkdir -p "$W/b-openssl-$A"
  (cd "$W/b-openssl-$A"; "$W/src/openssl/Configure" "darwin64-$A-cc" --prefix="$W/ossl-$A" --libdir=lib no-shared no-tests no-apps no-docs no-engine no-module; make -j4; make install_sw) > "$W/openssl-$A.log" 2>&1 || { tail -30 "$W/openssl-$A.log"; exit 1; }
done
mkdir -p "$I/lib"; cp -R "$W/ossl-arm64/include" "$W/ossl-arm64/lib" "$I/"
for l in libssl.a libcrypto.a; do lipo -create "$W/ossl-arm64/lib/$l" "$W/ossl-x86_64/lib/$l" -output "$I/lib/$l"; done

mk uriparser -DURIPARSER_BUILD_DOCS=OFF -DURIPARSER_BUILD_TESTS=OFF -DURIPARSER_BUILD_TOOLS=OFF
mk json-c -DBUILD_APPS=OFF -DBUILD_TESTING=OFF -DDISABLE_EXTRA_LIBS=ON
mk opus -DOPUS_BUILD_PROGRAMS=OFF
mk SDL -DSDL_SHARED=OFF -DSDL_STATIC=ON -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF
mk SDL_ttf -DSDLTTF_VENDORED=ON -DSDLTTF_HARFBUZZ=ON -DSDLTTF_PLUTOSVG=OFF -DSDLTTF_SAMPLES=OFF
mk freerdp -DWITH_SERVER=OFF -DWITH_PLATFORM_SERVER=OFF -DWITH_SAMPLE=OFF -DWITH_CLIENT_MAC=OFF -DWITH_CLIENT_SDL2=OFF -DWITH_CLIENT_SDL3=ON \
  -DWITH_SDL_LINK_SHARED=OFF -DWITH_X11=OFF -DWITH_FFMPEG=OFF -DWITH_SWSCALE=OFF -DWITH_OPENH264=OFF -DWITH_OPUS=ON -DWITH_FDK_AAC=OFF -DWITH_FAAC=OFF \
  -DWITH_FAAD2=OFF -DWITH_WEBVIEW=OFF -DWITH_MANPAGES=OFF -DWITH_KRB5=OFF -DWITH_PKCS11=OFF -DWITH_CUPS=OFF -DWITH_FUSE=OFF -DCHANNEL_URBDRC=OFF \
  -DCHANNEL_RDPEAR=OFF -DWITH_INTERNAL_RC4=ON -DWITH_INTERNAL_MD4=ON -DWITH_INTERNAL_MD5=ON -DWITH_JSONC_REQUIRED=ON -DWITH_VERBOSE_WINPR_ASSERT=OFF \
  -DBUILD_TESTING=OFF -DWITH_SIMD=ON
P=$(find "$I/bin" -name 'sdl*freerdp*' -type f | head -1); strip -S -x "$P"; cp "$P" "$W/out/sdl-freerdp"; codesign -f -s - "$W/out/sdl-freerdp"
ls -l "$W/out"; tar cJf "$W/freerdp-mac.tar.xz" -C "$W/out" .
shasum -a 256 "$W/freerdp-mac.tar.xz"
