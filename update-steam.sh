#!/usr/bin/env bash
set -euo pipefail

source_url='https://repo.steampowered.com/steam/pool/steam/s/steam/steam-launcher_1.0.0.87_amd64.deb'
sharun_url='https://raw.githubusercontent.com/pkgforge-dev/Anylinux-AppImages/main/useful-tools/quick-sharun.sh'
output_dir=$(cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d "$output_dir/.steam-build.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

curl -fL --retry 3 -o "$work/steam.deb" "$source_url"
printf '765aba9a0ed339a50226ceb614fcc9879a991ba184098bc8de920efb12c714a4  %s\n' "$work/steam.deb" | sha256sum -c -
curl -fL --retry 3 -o "$work/quick-sharun" "$sharun_url"
chmod +x "$work/quick-sharun"
version=$(dpkg-deb -f "$work/steam.deb" Version)
version=${version#*:}

mkdir -p "$work/AppDir/usr/lib/steam" "$work/AppDir/usr/bin"
dpkg-deb -x "$work/steam.deb" "$work/extracted"
cp "$work/extracted/usr/lib/steam/bin_steam.sh" "$work/AppDir/usr/lib/steam/"
cp "$work/extracted/usr/lib/steam/bootstraplinux_ubuntu12_32.tar.xz" "$work/AppDir/usr/lib/steam/"
ln -s ../lib/steam/bin_steam.sh "$work/AppDir/usr/bin/steam"
cp "$work/extracted/usr/share/applications/steam.desktop" "$work/AppDir/steam.desktop"
sed -i 's@Exec=/usr/bin/steam@Exec=steam@g' "$work/AppDir/steam.desktop"
cp "$work/extracted/usr/share/pixmaps/steam.png" "$work/AppDir/steam.png"
cp "$work/AppDir/steam.png" "$work/AppDir/.DirIcon"

cat > "$work/AppDir/AppRun" <<'RUN'
#!/bin/sh
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec "$here/usr/lib/steam/bin_steam.sh" "$@"
RUN
chmod +x "$work/AppDir/AppRun"

cd "$work"
APPDIR="$work/AppDir" OUTPATH="$work" OUTNAME="Steam-Launcher-${version}-x86_64.AppImage" ./quick-sharun --make-appimage
image="Steam-Launcher-${version}-x86_64.AppImage"
mv -- "$work/$image" "$output_dir/$image"
sha256sum "$output_dir/$image"
printf '打包完成：%s\n' "$output_dir/$image"
