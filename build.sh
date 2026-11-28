#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC="${1:-$HOME/openwrt-r101i-v25.12.6}"
TAG=v25.12.6
if [[ $(id -u) == 0 ]]; then echo 'Run as a normal user, not root.' >&2; exit 1; fi
if [[ ! -d "$SRC/.git" ]]; then git clone --depth 1 --branch "$TAG" https://github.com/openwrt/openwrt.git "$SRC"; fi
cd "$SRC"
[[ $(git describe --tags --exact-match HEAD) == "$TAG" ]] || { echo 'Wrong source version'; exit 1; }
D=target/linux/ramips
cp "$HERE/mt7628an_jbonecloud_r101i.dts" "$D/dts/"
if ! grep -Fq 'TARGET_DEVICES += jbonecloud_r101i' "$D/image/mt76x8.mk"; then printf '\n' >> "$D/image/mt76x8.mk"; cat "$HERE/device.mk" >> "$D/image/mt76x8.mk"; fi
python3 - "$D/mt76x8/base-files/etc/board.d/02_network" <<'PY'
import pathlib,sys
p=pathlib.Path(sys.argv[1]); s=p.read_text(); anchor='\tcase $board in\n'; entry='\tjbonecloud,r101i)\n\t\tucidef_add_switch "switch0"\n\t\tucidef_add_switch_attr "switch0" "enable" "false"\n\t\tucidef_set_interface_lan "eth0"\n\t\t;;\n';
if 'jbonecloud,r101i)' not in s:
 assert anchor in s
 p.write_text(s.replace(anchor,anchor+entry,1))
PY
./scripts/feeds update -a
./scripts/feeds install -a
cp "$HERE/config.seed" .config
make defconfig
# Refuse to silently lose required drivers / UI if package names changed.
for p in $(sed -n 's/^  DEVICE_PACKAGES := //p' "$HERE/device.mk"); do
 grep -Fxq "CONFIG_PACKAGE_${p}=y" .config || { echo "Required package not selected: $p" >&2; exit 1; }
done
grep -Fxq 'CONFIG_TARGET_ramips_mt76x8_DEVICE_jbonecloud_r101i=y' .config
make download -j"${JOBS:-4}"
make -j"${JOBS:-4}" V=s 2>&1 | tee "$HERE/build.log"
python3 "$HERE/check_ram.py" bin/targets/ramips/mt76x8 "$HERE/output"
printf '\nBuild outputs: %s/bin/targets/ramips/mt76x8\n' "$SRC"
printf 'Only output/ contains the diagnostic RAM image. Never flash it.\n'
