# ติดตั้ง LINE PC บน Linux (ฉบับภาษาไทย)

วิธีใช้ **LINE PC เวอร์ชัน 26.x** บน Ubuntu ผ่าน Wine สำหรับคนที่ทำตามวิธีเก่าแล้วเจอข้อความนี้

```
Security verification failed.
File : C:\windows\syswow64\gdiplus.dll
Reason : NO_SIGNATURE
```

## เครดิต
คู่มือนี้เกิดขึ้นได้เพราะผลงานเหล่านี้ ขอขอบคุณมากครับ

- **[xullul/line-linux](https://github.com/xullul/line-linux)**: เครื่องมือหลักที่ทำให้ LINE ใช้งานบน Linux ได้ ทั้งการเซ็นไฟล์ แพตช์รูปภาพ และตัวติดตั้ง เป็นผลงานของคุณ xullul
- **กลุ่ม Line Thai Linux User Community**: ผู้เขียนโพสต์วิธีติดตั้งภาษาไทยที่เป็นจุดเริ่มต้นของคู่มือนี้
- **[michaelyshung/line-desktop](https://github.com/michaelyshung/line-desktop)**: แนวทางการแทนที่ฟอนต์

สิ่งที่ repo นี้เพิ่มเข้ามาคือคำอธิบายภาษาไทย สคริปต์ตั้งฟอนต์ไทยและขนาดหน้าจอ และวิธีแก้ปัญหาที่เจอจากการติดตั้งจริง

> **ไม่ใช่โปรเจกต์ทางการ** ไม่เกี่ยวข้องกับ LY Corporation, WineHQ หรือ line-linux และไม่มีไฟล์ของ LINE หรือ Wine อยู่ใน repo นี้

## ผลการทดสอบ

ทดสอบบนเครื่องเดียว: Ubuntu 26.04 (GNOME, Wayland), NVIDIA, จอ 5K ขยาย 200%, LINE 26.7.0.4043, Wine 11.23 ที่ใส่แพตช์รูปภาพ เมื่อเดือนธันวาคม 2026

| ฟังก์ชัน | ผล |
|---|---|
| ล็อกอินและแชท | ใช้ได้ |
| เปิดรูปในแชท | ใช้ได้ (ต้องใช้ Wine ที่ใส่แพตช์) |
| โทรด้วยเสียง/วิดีโอ | ยังไม่ได้ทดสอบ |

## อ่านก่อนติดตั้ง

- LINE รุ่นใหม่ตรวจว่าไฟล์ระบบของ Windows มีลายเซ็นของ Microsoft หรือไม่ แต่ไฟล์ของ Wine ไม่มี line-linux จึงสร้างใบรับรองขึ้นเองในเครื่อง แล้วเซ็นไฟล์ Wine **เฉพาะในโฟลเดอร์ของ LINE** วิธีนี้คือการเลี่ยงการตรวจสอบของ LINE จึงอาจใช้ไม่ได้เมื่อ LINE อัปเดต
- อย่านำใบรับรองนี้ไปติดตั้งเป็นใบรับรองที่เชื่อถือได้ในระบบ
- Wine ไม่ใช่ sandbox: LINE อ่านไฟล์ทุกอย่างที่ผู้ใช้ของคุณอ่านได้
- อย่าโหลดตัวติดตั้ง LINE หรือโฟลเดอร์ LINE จากคนที่ไม่รู้จัก วิธีนี้ไม่ต้องก๊อปโฟลเดอร์ LINE, LineCall, LineMediaPlayer จาก Windows

## วิธีติดตั้ง

### 1. ติดตั้งแพ็กเกจที่ต้องใช้

```bash
sudo apt update
sudo apt install git curl osslsigncode openssl xclip mpv \
  python3-gi python3-cairo gir1.2-gtk-4.0 \
  fonts-symbola fonts-noto-core fonts-noto-cjk
```

### 2. โหลด line-linux รุ่นที่ตรวจแล้ว

```bash
git clone https://github.com/xullul/line-linux.git
cd line-linux
git checkout 6cd08439bb1f0234cadee3e96f348c60dc356832
```

เราอ่านสคริปต์ทั้งหมดของรุ่นนี้แล้วไม่พบโค้ดขโมยข้อมูล แต่การอ่านโค้ดไม่ใช่การรับประกัน หากใช้รุ่นที่ใหม่กว่า ควรอ่านส่วนที่เปลี่ยนไปก่อน

### 3. เลือก Wine

LINE 26.7 ต้องใช้ Wine ที่ใส่แพตช์จึงจะเปิดรูปได้ เลือกทางใดทางหนึ่ง

#### ทาง A: ใช้ Wine สำเร็จรูปของ line-linux (ง่าย)

```bash
./install.sh
```

สคริปต์จะโหลด Wine ประมาณ 157 MB และตรวจ checksum ให้ แต่คุณต้องเชื่อใจผู้พัฒนาว่าไฟล์นี้สร้างจากซอร์สที่เผยแพร่จริง *เราไม่ได้ทดสอบทางนี้*

#### ทาง B: คอมไพล์ Wine เอง (นานกว่า แต่ไม่ต้องเชื่อไฟล์สำเร็จรูป)

ใช้ซอร์สทางการจาก WineHQ กับ[แพตช์ของ line-linux](https://github.com/xullul/line-linux/blob/6cd08439bb1f0234cadee3e96f348c60dc356832/patches/wine-process-image-file-mapping.patch)

```bash
sudo apt install --no-install-recommends build-essential pkg-config bison flex \
  gcc-mingw-w64-i686 gcc-mingw-w64-x86-64 g++-mingw-w64-i686 g++-mingw-w64-x86-64 \
  libx11-dev libxext-dev libxrandr-dev libxi-dev libxcursor-dev libxfixes-dev \
  libxrender-dev libxcomposite-dev libxinerama-dev libxxf86vm-dev \
  libfreetype-dev libfontconfig-dev libgnutls28-dev libgl-dev libegl-dev libvulkan-dev \
  libpulse-dev libasound2-dev libdbus-1-dev libwayland-dev libxkbcommon-dev \
  libxkbregistry-dev libudev-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev

JOBS=8 ./patches/build-wine.sh
```

ปรับ `JOBS` ให้น้อยกว่าจำนวนเธรดของ CPU เพื่อให้เครื่องยังใช้งานอย่างอื่นได้ เมื่อเสร็จแล้วให้ LINE ใช้ Wine ตัวนี้

```bash
./bin/line-linux prefix ~/.local/share/line-linux/prefix \
  ~/.local/opt/line-linux-wine-11.23/bin/wine
./install.sh
```

Wine นี้อยู่แยกจาก Wine ของระบบ และไม่รองรับเว็บแคม เครื่องพิมพ์ และสแกนเนอร์ เพราะไม่ได้ติดตั้งแพ็กเกจส่วนนั้น

*เราติดตั้ง line-linux ก่อนแล้วจึงเปลี่ยนมาใช้ Wine ตัวนี้ ลำดับด้านบนย่อให้สั้นลงและยังไม่ได้ทดสอบตั้งแต่ต้นจนจบ*

### 4. ติดตั้งและล็อกอิน

1. เมื่อหน้าต่างติดตั้งขึ้นมา ให้ยอมรับข้อตกลงแล้วกดปุ่มสีเขียว
2. **เอาเครื่องหมายหน้า "Run LINE when Windows starts" ออก** ([เหตุผล](#ข้อความ-no_signature-กลับมาอีก))
3. ล็อกอินด้วย QR code จะได้ไม่ต้องพิมพ์รหัสผ่าน

### 5. ตั้งฟอนต์ไทยและขนาดหน้าจอ

ปิด LINE ให้สนิทก่อน แล้วรัน

```bash
cd ..
git clone https://github.com/Mysterioucz/line-linux-thai.git
./line-linux-thai/fix-fonts.sh
```

สคริปต์จะใช้ Noto Sans กับ Noto Sans Thai แทนฟอนต์ของ Windows และตั้งขนาดตามหน้าจอ ถ้าใหญ่หรือเล็กไป กำหนดเองได้ เช่น 150%:

```bash
LINE_DPI=144 ./line-linux-thai/fix-fonts.sh
```

จากนั้นเปิด **LINE** จากเมนูแอป อย่าเปิด `LINE.exe` โดยตรง เพราะจะข้ามขั้นตอนตรวจลายเซ็น

## ปัญหาที่พบบ่อย

เริ่มจากคำสั่งนี้เสมอ

```bash
~/.local/bin/line-linux doctor
```

### `WINEARCH is set to 'win32' but this is not supported in wow64 mode`

ข้ามได้เลย คำสั่ง `WINEARCH=win32` มาจากวิธีเก่า Wine รุ่นใหม่รันโปรแกรม 32 บิตได้โดยไม่ต้องตั้งค่านี้

### `winetricks gdiplus` แล้วยังขึ้น `NO_SIGNATURE`

ไม่ช่วย เพราะไฟล์ gdiplus ของ Microsoft ตัวนั้นไม่มีลายเซ็นในตัวไฟล์เช่นกัน ต้องเซ็นด้วย line-linux

### ล็อกอินแล้วค้าง (Not responding)

บนเครื่องที่ทดสอบ LINE 26.7 ค้างทุกครั้งเมื่อใช้ Wine 10 ของ Ubuntu 26.04 ทั้งแบบรหัสผ่านและ QR code และหายเมื่อเปลี่ยนเป็น Wine 11.23

### เปิดรูปไม่ได้

Wine ที่ใช้ยังไม่มีแพตช์ ดู[ขั้นตอนที่ 3](#3-เลือก-wine) และ[รายละเอียดปัญหา](https://github.com/xullul/line-linux/issues/4)

### ข้อความ `NO_SIGNATURE` กลับมาอีก

มักเกิดหลังอัปเดต Wine ปิด LINE แล้วรัน

```bash
~/.local/bin/line-linux sign
```

ถ้าเปิด "Run LINE when Windows starts" ไว้ LINE จะเปิดตัวเองระหว่างอัปเดต Wine ก่อนที่ไฟล์จะถูกเซ็น ให้กด Cancel, ปิด LINE, ปิดตัวเลือกนี้ แล้วเซ็นใหม่

### ไอคอน LINE ในแถบด้านข้างเป็นรูปเฟืองสีเทา

line-linux รุ่นที่ใช้ในคู่มือนี้หาไอคอนในโฟลเดอร์ `bin/current` แต่ LINE 26.7 ที่ติดตั้งใหม่ใช้โฟลเดอร์ชื่อตามเลขรุ่น จึงไม่ได้ก๊อปไอคอนมา ให้ก๊อปเอง

```bash
icons=~/.local/share/icons/hicolor
mkdir -p "$icons/256x256/apps"
cp "$(find ~/.local/share/line-linux/prefix/drive_c/users/*/AppData/Local/LINE/bin \
  -name 'Square44x44Logo.targetsize-256.png' | sort -V | tail -1)" \
  "$icons/256x256/apps/line-messenger.png"
gtk-update-icon-cache -f -t "$icons"
```

หน้าต่างดูรูปเป็นอีกโปรแกรมหนึ่ง ถ้าอยากให้ใช้ไอคอน LINE ด้วย ให้เพิ่มไฟล์นี้

```bash
cat > ~/.local/share/applications/line-messenger-viewer.desktop <<EOF
[Desktop Entry]
Type=Application
Name=LINE Photo Viewer
Exec="$HOME/.local/bin/line-linux" launch
Icon=line-messenger
NoDisplay=true
StartupWMClass=linemediaplayer.exe
EOF
```

แล้วปิด LINE และเปิดใหม่ ถ้ายังเป็นรูปเฟือง ให้ล็อกเอาต์จาก Ubuntu แล้วเข้าใหม่

### เปลี่ยน Wine แล้วแต่อาการเหมือนเดิม

ถ้า Wine สองตัวมีเลขรุ่นเดียวกัน (เช่น 11.23 ทั้งคู่) line-linux จะไม่รู้ว่าเปลี่ยนแล้ว ให้ปิด LINE แล้วบังคับอัปเดต

```bash
rm ~/.local/share/line-linux/prefix/.line-linux-signed
~/.local/bin/line-linux sign
```

## ถอนการติดตั้ง

```bash
~/.local/bin/line-linux uninstall
```

คำสั่งนี้เก็บโปรแกรม LINE และข้อมูลไว้ที่ `~/.local/share/line-linux/prefix` ลบโฟลเดอร์นั้นเองได้ถ้าไม่ต้องการแล้ว ถ้าเพิ่มไฟล์ `line-messenger-viewer.desktop` ไว้ ให้ลบไฟล์นั้นด้วย

## สัญญาอนุญาต

[MIT](LICENSE) สำหรับคู่มือและสคริปต์ใน repo นี้เท่านั้น line-linux, Wine และ LINE มีสัญญาอนุญาตของตัวเอง
