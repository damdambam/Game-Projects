#!/bin/sh
# 갈무리11(OFL-1.1)을 npm에서 받아 상용 한글 2,350자 + ASCII로 줄여 app/assets/fonts 에 넣는다.
set -e
APP="$1"; WORK=$(mktemp -d -p "$HOME")
cd "$WORK"
curl -sSL https://registry.npmjs.org/galmuri/-/galmuri-2.40.3.tgz -o g.tgz
mkdir x && tar xzf g.tgz -C x
python3 -I -c "
s=[]
for hi in range(0xB0,0xC9):
  for lo in range(0xA1,0xFF):
    try: s.append(bytes([hi,lo]).decode('euc-kr'))
    except Exception: pass
s+=[chr(c) for c in range(0x20,0x7f)]
s+=list('·…★☆♥♡→←↑↓○●◆■□※×÷₩%‘’“”「」')
open('chars.txt','w').write(''.join(s))"
pip install -q fonttools >/dev/null 2>&1 || true
pyftsubset x/package/dist/Galmuri11.ttf --text-file=chars.txt --output-file="$APP/assets/fonts/Galmuri11.ttf"
cp x/package/dist/LICENSE.txt "$APP/assets/fonts/Galmuri-OFL.txt"
echo "font ok"
