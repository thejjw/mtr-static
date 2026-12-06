#!/bin/sh
set -eu
arch=$1
root=$(pwd)
version=0.96
commit=f392168771570b0fdc104c38dea6bbc2ce585710
apk add --no-cache build-base autoconf automake pkgconf ncurses-dev ncurses-static jansson-dev jansson-static curl linux-headers binutils
work=$(mktemp -d)
archive=mtr-$version.tar.gz
curl -fLsS "https://codeload.github.com/traviscross/mtr/tar.gz/$commit" -o "$work/$archive"
mkdir "$work/src" "$work/package" "$root/dist"
tar -xzf "$work/$archive" -C "$work/src" --strip-components=1
cd "$work/src"
./bootstrap.sh
LDFLAGS=-static ./configure --without-gtk
make -j2
for binary in mtr mtr-packet; do
    readelf -h "$binary" >/dev/null
    if readelf -l "$binary" | grep -q INTERP; then exit 1; fi
    if readelf -d "$binary" | grep -q NEEDED; then exit 1; fi
    cp "$binary" "$work/package/"
done
cp COPYING "$work/package/"
cat >"$work/package/run-mtr" <<'EOF'
#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
export MTR_PACKET="$here/mtr-packet"
exec "$here/mtr" "$@"
EOF
chmod +x "$work/package/run-mtr"
cd "$work"
./package/run-mtr --report --report-cycles 2 --no-dns 127.0.0.1
tar -czf "$root/dist/mtr-$version-$arch-linux-musl.tar.gz" -C package .
cp "$archive" "$root/dist/mtr-$version-$arch-source.tar.gz"
cd "$root/dist"
sha256sum ./*.tar.gz > SHA256SUMS
