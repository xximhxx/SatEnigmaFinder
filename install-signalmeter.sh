#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    printf '%s\n' "Usage: sh install-signalmeter.sh HTTPS_RELEASE_ASSET_URL" >&2
    exit 2
fi
base=${1%/}
case "$base" in
    https://?*) ;;
    *) printf '%s\n' "Use an HTTPS release asset URL." >&2; exit 2 ;;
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
    dpkg)
        package=enigma2-plugin-extensions-signalmeterfirebase_1.12.0_all.deb
        checksum=36b044e6502c4084de73f526e275dfad0d398718d9ede14dba1d839b6536ed8f
        ;;
    opkg)
        package=enigma2-plugin-extensions-signalmeterfirebase_1.12.0_all.ipk
        checksum=36b044e6502c4084de73f526e275dfad0d398718d9ede14dba1d839b6536ed8f
        ;;
esac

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
printf '%s\n' "Signal Meter 1.12.0 installed. Restart the Enigma2 interface to load it."
