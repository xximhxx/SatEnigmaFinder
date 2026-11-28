#!/bin/sh
set -eu
base=${1:-https://raw.githubusercontent.com/xximhxx/SatEnigmaFinder/main}
base=${base%/}
case "$base" in
    https://?*) ;;
    *) printf '%s\n' "Use an HTTPS package directory URL." >&2; exit 2 ;;
esac
if [ "$(id -u)" -ne 0 ]; then
    printf '%s\n' "Log in as root on the receiver." >&2
    exit 1
fi
if command -v dpkg >/dev/null 2>&1 && [ -f /var/lib/dpkg/status ]; then
    manager=dpkg
elif command -v opkg >/dev/null 2>&1; then
    manager=opkg
elif command -v dpkg >/dev/null 2>&1; then
    manager=dpkg
else
    printf '%s\n' "This Enigma2 image needs dpkg or opkg." >&2
    exit 1
fi
case "$manager" in
    dpkg) package=enigma2-plugin-extensions-signalmeterfirebase_1.14.0_all.deb ;;
    opkg) package=enigma2-plugin-extensions-signalmeterfirebase_1.14.0_all.ipk ;;
esac
checksum=52ffd6d2e693356a4b72afd033a501c5b1b36ca842e291aee688f63c3dea0a1c
workdir=$(mktemp -d /tmp/signalmeter.XXXXXX)
file=$workdir/$package
trap 'rm -f "$file"; rmdir "$workdir"' 0
trap 'exit 1' HUP INT TERM
if command -v curl >/dev/null 2>&1; then
    curl -fsSL -o "$file" "$base/$package"
else
    wget -O "$file" "$base/$package"
fi
if command -v sha256sum >/dev/null 2>&1; then
    digest=$(sha256sum "$file")
elif command -v busybox >/dev/null 2>&1 && digest=$(busybox sha256sum "$file" 2>/dev/null); then
    :
elif command -v openssl >/dev/null 2>&1; then
    digest=$(openssl dgst -sha256 -r "$file")
else
    printf '%s\n' "No SHA-256 verification tool is available on this receiver." >&2
    exit 1
fi
if [ "${digest%% *}" != "$checksum" ]; then
    printf '%s\n' "Package checksum mismatch. Installation cancelled." >&2
    exit 1
fi
case "$manager" in
    dpkg) dpkg -i "$file" ;;
    opkg) opkg install "$file" ;;
esac
printf '%s\n' "Signal Meter 1.14.0 installed. Restart the Enigma2 interface."
