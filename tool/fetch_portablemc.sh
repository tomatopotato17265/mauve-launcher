#!/usr/bin/env bash
# Download for all platforms: tool/fetch_portablemc.sh
# Download only the named platforms: tool/fetch_portablemc.sh `platform-name`
#
# Needs curl, tar, unzip (Windows builds) and sha256sum or shasum.
# On Windows, run it from Git Bash.
#
# To upgrade, change VERSION and the checksums below. GitHub lists each
# asset's SHA-256 on the release page.
set -euo pipefail

VERSION=5.0.6

ASSETS="
linux-aarch64   linux-aarch64-gnu.tar.gz    7be0cd0060d1516b97a6398196a372d5e23f41be2e4a28667c3ddef5b6150c02
linux-arm       linux-arm-gnueabihf.tar.gz  f6a38682eb2dc56ed850b210a614cfd03f2f74b738dc5ab569e10a1f2ce2a79c
linux-i686      linux-i686-gnu.tar.gz       bad83525d0053e819b544adf938508be738bbedd64f87c98a99fd4e4d70b0442
linux-x86_64    linux-x86_64-gnu.tar.gz     9b55d0d75b4e5a30d697109869a301009c5927883d34746ce212605e8a61ecad
macos-aarch64   macos-aarch64.tar.gz        be8c181a0292bce7e61f3de25af1cc17c2a5b75d71b0b7c96af6342ca234037a
macos-x86_64    macos-x86_64.tar.gz         725fc01f85795882b1231ed0445d866250b4e5bb87f91410fda74562a334f183
windows-i686    windows-i686-msvc.zip       a8ef5bdbe94221146015b0b22cc4da2c3efbbbd9142ec69821a5d4b692074033
windows-x86_64  windows-x86_64-msvc.zip     e693a0d05bbf87411ae5c0967e04c2f461ec2005cbbdf6536e4195ff3fafac89
"

dest="$(cd "$(dirname "$0")/.." && pwd)/assets/bin/PortableMC"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

sha256() {
  if command -v sha256sum >/dev/null; then
    sha256sum "$1"
  else
    shasum -a 256 "$1"
  fi | cut -d ' ' -f 1
}

fetch() {
  local platform=$1 suffix=$2 expected=$3
  local name="portablemc-$VERSION-$suffix"
  local archive="$tmp/$name" out="$tmp/$platform" actual binary=portablemc

  echo "Fetching $platform"
  curl --fail --silent --show-error --location --retry 3 --output "$archive" \
    "https://github.com/theorzr/portablemc/releases/download/v$VERSION/$name"

  actual="$(sha256 "$archive")"
  if [ "$actual" != "$expected" ]; then
    echo "Checksum mismatch for $name: expected $expected, got $actual" >&2
    exit 1
  fi

  mkdir "$out"
  case $suffix in
    *.zip)
      binary=portablemc.exe
      unzip -qj "$archive" -d "$out"
      ;;
    *) tar -xzf "$archive" -C "$out" --strip-components 1 ;;
  esac

  mkdir -p "$dest/$platform"
  cp "$out/$binary" "$dest/$platform/$binary"
  chmod +x "$dest/$platform/$binary"
  tr -d '\r' <"$out/LICENSE" >"$dest/LICENSE"
}

known="$(echo "$ASSETS" | awk 'NF { print $1 }')"
[ $# -gt 0 ] || set -- $known

for wanted in "$@"; do
  if ! grep -qx -- "$wanted" <<<"$known"; then
    echo "Unknown platform: $wanted" >&2
    echo "Choose from:" $known >&2
    exit 1
  fi
done

for wanted in "$@"; do
  read -r platform suffix expected <<<"$(echo "$ASSETS" | awk -v p="$wanted" '$1 == p')"
  fetch "$platform" "$suffix" "$expected"
done

echo "PortableMC $VERSION is in $dest"
