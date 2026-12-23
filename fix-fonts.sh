#!/usr/bin/env bash
# ตั้งค่าฟอนต์ไทย/อังกฤษ และขนาดหน้าจอ (DPI) ให้ LINE ที่ติดตั้งด้วย line-linux
#
#   ./fix-fonts.sh              ใช้ DPI ตามหน้าจอของเครื่อง
#   LINE_DPI=144 ./fix-fonts.sh กำหนดเอง (96=100%, 144=150%, 192=200%)
set -euo pipefail

die() { echo "error: $*" >&2; exit 1; }
data=${XDG_DATA_HOME:-$HOME/.local/share}/line-linux
config=${XDG_CONFIG_HOME:-$HOME/.config}/line-linux/config
saved() { [[ -f $config ]] && sed -n "s/^$1=//p" "$config" | tail -1; return 0; }

# หา prefix และ Wine ตัวเดียวกับที่ line-linux ใช้
prefix=${LINE_PREFIX:-$(saved LINE_PREFIX)}; prefix=${prefix:-$data/prefix}
wine=${LINE_WINE:-$(saved LINE_WINE)}
[[ -n $wine || ! -x $data/app/wine/bin/wine ]] || wine=$data/app/wine/bin/wine
wine=${wine:-wine}

[[ -f $prefix/system.reg ]] || die "ไม่พบ LINE ที่ $prefix (ติดตั้ง line-linux ก่อน)"
command -v "$wine" >/dev/null || die "ไม่พบ Wine: $wine"
! pgrep -u "$(id -u)" -f '\\LINE\.exe' >/dev/null || die "ปิด LINE ก่อน (คลิกขวาที่ไอคอน LINE > Quit) แล้วรันใหม่"
for f in 'Noto Sans' 'Noto Sans Thai'; do
  [[ -n $(fc-list "$f" file) ]] || die "ไม่พบฟอนต์ $f: sudo apt install fonts-noto-core"
done

dpi=${LINE_DPI:-$(xrdb -query 2>/dev/null | sed -nE 's/^Xft\.dpi:[[:space:]]*([0-9]+).*/\1/p' | head -1)}
dpi=${dpi:-96}
[[ $dpi =~ ^[1-9][0-9]{1,2}$ ]] && (( dpi >= 96 && dpi <= 480 )) || die "DPI ต้องอยู่ระหว่าง 96 ถึง 480: $dpi"

export WINEPREFIX=$prefix WINEDEBUG=-all
[[ ! -f $data/fontconfig.conf ]] || export FONTCONFIG_FILE=$data/fontconfig.conf
reg() { "$wine" reg add "$1" /v "$2" /t "$3" /d "$4" /f >/dev/null || die "ตั้งค่า $2 ไม่สำเร็จ"; }

fonts='HKCU\Software\Wine\Fonts\Replacements'
reg "$fonts" 'Segoe UI' REG_SZ 'Noto Sans'
reg "$fonts" 'Segoe UI Variable' REG_SZ 'Noto Sans'
reg "$fonts" 'Leelawadee UI' REG_SZ 'Noto Sans Thai'
reg "$fonts" 'Leelawadee' REG_SZ 'Noto Sans Thai'

# ตัวอักษรที่ฟอนต์หลักไม่มี ให้ไปใช้ฟอนต์ไทย แล้วจึงจีน/ญี่ปุ่น/เกาหลี
link='HKLM\Software\Microsoft\Windows NT\CurrentVersion\FontLink\SystemLink'
for f in 'Segoe UI' 'Noto Sans' Tahoma Arial 'Microsoft Sans Serif'; do
  reg "$link" "$f" REG_MULTI_SZ 'NotoSansThai-Regular.ttf,Noto Sans Thai\0NotoSansCJK-Regular.ttc,Noto Sans CJK JP'
done

desktop='HKCU\Control Panel\Desktop'
reg "$desktop" FontSmoothing REG_SZ 2
reg "$desktop" FontSmoothingType REG_DWORD 2
reg "$desktop" FontSmoothingGamma REG_DWORD 1400
reg "$desktop" LogPixels REG_DWORD "$dpi"

echo "เรียบร้อย: Noto Sans + Noto Sans Thai, DPI $dpi  เปิด LINE ใหม่ได้เลย"
