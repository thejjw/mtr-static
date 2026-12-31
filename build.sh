#!/bin/sh
set -eu
arch=$1
test "$(uname -m)" = "$arch"
root=$(pwd)
(cd "$root/sources"; sha256sum -c SHA256SUMS)
version=0.97
commit=46bad4f9bc0428f4790c77a901ee50e69c4ac436
apk add --no-cache build-base autoconf automake pkgconf ncurses-dev ncurses-static jansson-dev jansson-static curl linux-headers binutils
test "$(apk info -v | grep -Ec '^(musl-dev-1\.2\.5-r25|jansson-static-2\.14\.1-r0|ncurses-static-6\.5_p20251123-r0)$')" -eq 3
work=$(mktemp -d)
archive=mtr-$version.tar.gz
cp "$root/sources/mtr-$version-source.tar.gz" "$work/$archive"
printf '%s  %s\n' ac1775a266b5eac080f6194ad7d0cc0c84116ba9b573a1d824206669effe6cf2 "$work/$archive" | sha256sum -c
mkdir "$work/src" "$work/package" "$root/dist"
tar -xzf "$work/$archive" -C "$work/src" --strip-components=1
cd "$work/src"
printf '%s\n' "$version" > .tarball-version
./bootstrap.sh
# MTR 0.97 on musl: curses.h declares addwstr only with this macro. Fixed after
# the release by upstream PR 669 (3028aed4); drop the flag with the next version.
CPPFLAGS=-D_XOPEN_SOURCE_EXTENDED=1 LDFLAGS=-static ./configure --without-gtk
make -j2
./mtr --version | grep -F "$version"
for binary in mtr mtr-packet; do
    readelf -h "$binary" >/dev/null
    if readelf -l "$binary" | grep -q INTERP; then exit 1; fi
    if readelf -d "$binary" | grep -q NEEDED; then exit 1; fi
    cp "$binary" "$work/package/"
done
cp COPYING "$work/package/"
mkdir "$work/package/licenses"
cp "$root/sources/musl-1.2.5.tar.gz" "$work/musl.tar.gz"
printf '%s  %s\n' a9a118bbe84d8764da0ea0d28b3ab3fae8477fc7e4085d90102b8596fc7c75e4 "$work/musl.tar.gz" | sha256sum -c
tar -xOzf "$work/musl.tar.gz" musl-1.2.5/COPYRIGHT > "$work/package/licenses/musl.txt"
cp "$root/sources/jansson-2.14.1.tar.gz" "$work/jansson.tar.gz"
printf '%s  %s\n' 2521cd51a9641d7a4e457f7215a4cd5bb176f690bc11715ddeec483e85d9e2b3 "$work/jansson.tar.gz" | sha256sum -c
tar -xOzf "$work/jansson.tar.gz" jansson-2.14.1/LICENSE > "$work/package/licenses/jansson.txt"
cp "$root/sources/ncurses-6.5-20251123.tgz" "$work/ncurses.tar.gz"
printf '%s  %s\n' 3fe6f4dd90f82900b837c41d6053a4c81585792181e36a5d7bab96f7349ad508 "$work/ncurses.tar.gz" | sha256sum -c
tar -xOzf "$work/ncurses.tar.gz" ncurses-6.5-20251123/COPYING > "$work/package/licenses/ncurses.txt"
apk info -v > "$work/package/build-packages.txt"
cat >"$work/package/run-mtr" <<'EOF'
#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
export MTR_PACKET="$here/mtr-packet"
exec "$here/mtr" "$@"
EOF
chmod +x "$work/package/run-mtr"
cd "$work"
./package/run-mtr --report --report-cycles 2 --no-dns 127.0.0.1 > "$work/loopback.txt"
cat "$work/loopback.txt"
grep -E "127\.0\.0\.1[[:space:]]+0\.0+%" "$work/loopback.txt"
bundle="mtr-$version-$arch-linux-musl"
mv "$work/package" "$work/$bundle"
tar -czf "$root/dist/$bundle.tar.gz" -C "$work" "$bundle"
cp "$work/$archive" "$root/dist/mtr-$version-source.tar.gz"
cp "$work/musl.tar.gz" "$root/dist/musl-1.2.5.tar.gz"
cp "$work/jansson.tar.gz" "$root/dist/jansson-2.14.1.tar.gz"
cp "$work/ncurses.tar.gz" "$root/dist/ncurses-6.5-20251123.tgz"
cd "$root/dist"
sha256sum ./*.tar.gz ./*.tgz > SHA256SUMS
