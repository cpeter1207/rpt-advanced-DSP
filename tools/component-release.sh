#!/bin/bash
set -euo pipefail
unit=${GITHUB_REF_NAME%/v*}
upstream=${GITHUB_REF_NAME#*/v}
control=components/$unit/debian/control
version=$(dpkg-parsechangelog -l"components/$unit/debian/changelog" -SVersion)
expected=${upstream/-/\~}
test "${version%-*}" = "${expected/alpha./alpha}"
mapfile -t packages < <(sed -n 's/^Package: //p' "$control")
test "${#packages[@]}" -eq 2
packages+=("${packages[0]}-dbgsym")
if [[ $unit == rptadv-rnnoise-adapter ]]; then packages+=(librnnoise0 librnnoise-dev); fi
mkdir release
for arch in amd64 arm64; do
    for pkg in "${packages[@]}"; do
        matches=("$arch/${pkg}_"*"_$arch.deb")
        test "${#matches[@]}" -eq 1
        file=${matches[0]}
        test "$(dpkg-deb -f "$file" Package)" = "$pkg"
        test "$(dpkg-deb -f "$file" Architecture)" = "$arch"
        case "$pkg" in
            librnnoise0|librnnoise-dev) ;; # The packaged upstream dependency has its own version.
            *) test "$(dpkg-deb -f "$file" Version)" = "$version" ;;
        esac
        name=${file##*/}
        cp "$file" "release/${name//\~/.}"
    done
done
sources=(amd64/*.tar.gz)
test "${#sources[@]}" -eq 1
cp "${sources[0]}" release/
