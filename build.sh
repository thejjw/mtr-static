#!/bin/sh
set -eu
arch=$1
test "$(uname -m)" = "$arch"
root=$(pwd)
version=0.96
commit=f392168771570b0fdc104c38dea6bbc2ce585710
apk add --no-cache build-base autoconf automake pkgconf ncurses-dev ncurses-static jansson-dev jansson-static curl linux-headers binutils
test "$(apk info -v | grep -Ec '^(musl-dev-1\.2\.5-r24|jansson-static-2\.14\.1-r0|ncurses-static-6\.5_p20251123-r0)
work=$(mktemp -d)
archive=mtr-$version.tar.gz
curl -fLsS "https://codeload.github.com/traviscross/mtr/tar.gz/$commit" -o "$work/$archive"
printf '%s  %s\n' 9ba4af3098fe64470b0839a40c1be3e1aa33a3bca03ff51bd5c7d5c7964adbb9 "$work/$archive" | sha256sum -c
mkdir "$work/src" "$work/package" "$root/dist"
tar -xzf "$work/$archive" -C "$work/src" --strip-components=1
cd "$work/src"
printf '%s\n' "$version" > .tarball-version
./bootstrap.sh
LDFLAGS=-static ./configure --without-gtk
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
curl -fLsS https://distfiles.alpinelinux.org/distfiles/v3.23/musl-1.2.5.tar.gz -o "$work/musl.tar.gz"
printf '%s  %s\n' a9a118bbe84d8764da0ea0d28b3ab3fae8477fc7e4085d90102b8596fc7c75e4 "$work/musl.tar.gz" | sha256sum -c
tar -xOzf "$work/musl.tar.gz" musl-1.2.5/COPYRIGHT > "$work/package/licenses/musl.txt"
curl -fLsS https://github.com/akheron/jansson/releases/download/v2.14.1/jansson-2.14.1.tar.gz -o "$work/jansson.tar.gz"
printf '%s  %s\n' 2521cd51a9641d7a4e457f7215a4cd5bb176f690bc11715ddeec483e85d9e2b3 "$work/jansson.tar.gz" | sha256sum -c
tar -xOzf "$work/jansson.tar.gz" jansson-2.14.1/LICENSE > "$work/package/licenses/jansson.txt"
curl -fLsS https://distfiles.alpinelinux.org/distfiles/v3.23/ncurses-6.5-20251123.tgz -o "$work/ncurses.tar.gz"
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
grep -E "127\.0\.0\.1[[:space:]]+0\.0%" "$work/loopback.txt"
bundle="mtr-$version-$arch-linux-musl"
mv "$work/package" "$work/$bundle"
tar -czf "$root/dist/$bundle.tar.gz" -C "$work" "$bundle"
cp "$archive" "$root/dist/mtr-$version-$arch-source.tar.gz"
cd "$root/dist"
sha256sum ./*.tar.gz > SHA256SUMS
)" -eq 3
work=$(mktemp -d)
archive=mtr-$version.tar.gz
curl -fLsS "https://codeload.github.com/traviscross/mtr/tar.gz/$commit" -o "$work/$archive"
printf '%s  %s\n' 9ba4af3098fe64470b0839a40c1be3e1aa33a3bca03ff51bd5c7d5c7964adbb9 "$work/$archive" | sha256sum -c
mkdir "$work/src" "$work/package" "$root/dist"
tar -xzf "$work/$archive" -C "$work/src" --strip-components=1
cd "$work/src"
printf '%s\n' "$version" > .tarball-version
./bootstrap.sh
LDFLAGS=-static ./configure --without-gtk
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
curl -fLsS https://distfiles.alpinelinux.org/distfiles/v3.23/musl-1.2.5.tar.gz -o "$work/musl.tar.gz"
printf '%s  %s\n' a9a118bbe84d8764da0ea0d28b3ab3fae8477fc7e4085d90102b8596fc7c75e4 "$work/musl.tar.gz" | sha256sum -c
tar -xOzf "$work/musl.tar.gz" musl-1.2.5/COPYRIGHT > "$work/package/licenses/musl.txt"
curl -fLsS https://github.com/akheron/jansson/releases/download/v2.14.1/jansson-2.14.1.tar.gz -o "$work/jansson.tar.gz"
printf '%s  %s\n' 2521cd51a9641d7a4e457f7215a4cd5bb176f690bc11715ddeec483e85d9e2b3 "$work/jansson.tar.gz" | sha256sum -c
tar -xOzf "$work/jansson.tar.gz" jansson-2.14.1/LICENSE > "$work/package/licenses/jansson.txt"
curl -fLsS https://distfiles.alpinelinux.org/distfiles/v3.23/ncurses-6.5-20251123.tgz -o "$work/ncurses.tar.gz"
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
grep -E "127\.0\.0\.1[[:space:]]+0\.0%" "$work/loopback.txt"
bundle="mtr-$version-$arch-linux-musl"
mv "$work/package" "$work/$bundle"
tar -czf "$root/dist/$bundle.tar.gz" -C "$work" "$bundle"
cp "$archive" "$root/dist/mtr-$version-$arch-source.tar.gz"
cd "$root/dist"
sha256sum ./*.tar.gz > SHA256SUMS
