#!/usr/bin/env bash
# 가로 영상을 쇼츠(1080x1920 세로) 형식으로 바꿔 주는 무료 스크립트 (ffmpeg만 필요)
#
# 구성: 흐린 확대 배경 + 가운데 원본 영상 + 위쪽 두 줄 제목(흰색/초록) + 아래쪽 로고 글씨
#
# 사용법:
#   tools/make-shorts.sh 입력.mp4 "제목 첫 줄" "제목 둘째 줄" 출력.mp4 ["아래 로고 글씨"] [시작초] [길이초]
# 예:
#   tools/make-shorts.sh animation/light-vs-dark.mp4 "그 시절 아이온이" "낭만 그 자체였던 이유" shorts.mp4 "빛과 어둠" 0 25
set -euo pipefail

IN="$1"; L1="$2"; L2="$3"; OUT="$4"
LOGO="${5:-}"; START="${6:-0}"; DUR="${7:-59}"
FONT="${FONT:-$(dirname "$0")/fonts/BlackHanSans.ttf}"

esc() { printf '%s' "$1" | sed -e "s/\\\\/\\\\\\\\/g" -e "s/'/\\\\'/g" -e "s/:/\\\\:/g" -e "s/%/\\\\%/g"; }

TXT="drawtext=fontfile='$FONT':text='$(esc "$L1")':fontsize=72:fontcolor=white:borderw=6:bordercolor=black:x=(w-text_w)/2:y=330,"
TXT+="drawtext=fontfile='$FONT':text='$(esc "$L2")':fontsize=72:fontcolor=0x7CFF4F:borderw=6:bordercolor=black:x=(w-text_w)/2:y=420"
if [ -n "$LOGO" ]; then
  TXT+=",drawtext=fontfile='$FONT':text='$(esc "$LOGO")':fontsize=96:fontcolor=0xFFD23F:borderw=8:bordercolor=0x1A3D8F:x=(w-text_w)/2:y=1500"
fi

ffmpeg -y -loglevel error -ss "$START" -t "$DUR" -i "$IN" -filter_complex "
[0:v]split[a][b];
[a]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=30:3,eq=brightness=-0.25[bg];
[b]scale=1080:-2[fg];
[bg][fg]overlay=(W-w)/2:(H-h)/2,$TXT[v]" \
  -map "[v]" -map 0:a? -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart "$OUT"

echo "완료: $OUT"
