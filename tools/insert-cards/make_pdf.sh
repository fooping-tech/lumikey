#!/bin/zsh
# lumikey 同梱カードの印刷用 PDF (A4) を作ります。
#
#   ./make_pdf.sh                  beginner と challenger を A4 1枚分ずつ
#   ./make_pdf.sh beginner 30      beginner を 30 枚分 (A4 に入る枚数の倍数に切り上げ)
#   ./make_pdf.sh challenger 50
#   ./make_pdf.sh both 28
#
# 出力先: このフォルダの out/ 。文面とカードサイズは cards.config.js で変更します。
# QRコードと書体の読み込みにインターネット接続が必要です。印刷時は「実際のサイズ (100%)」を選んでください。
set -eu

DIR="${0:A:h}"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
MODEL="${1:-both}"
COPIES="${2:-}"

if [[ ! -x "$CHROME" ]]; then
  echo "Google Chrome が見つかりません。CHROME=/path/to/chrome を指定してください。" >&2
  exit 1
fi

case "$MODEL" in
  both) MODELS=(beginner challenger) ;;
  beginner|challenger) MODELS=("$MODEL") ;;
  *) echo "モデルは beginner / challenger / both のいずれかです: $MODEL" >&2; exit 1 ;;
esac

if [[ -n "$COPIES" && ! "$COPIES" =~ '^[0-9]+$' ]]; then
  echo "枚数は数字で指定してください: $COPIES" >&2
  exit 1
fi

mkdir -p "$DIR/out"
for m in $MODELS; do
  out="$DIR/out/lumikey-$m-cards.pdf"
  url="file://$DIR/cards.html?model=$m"
  [[ -n "$COPIES" ]] && url="$url&copies=$COPIES"
  "$CHROME" --headless=new --disable-gpu --no-pdf-header-footer \
    --virtual-time-budget=8000 --print-to-pdf="$out" "$url" >/dev/null 2>&1
  if [[ ! -s "$out" ]]; then
    echo "PDF を作れませんでした: $out" >&2
    exit 1
  fi
  echo "作成: $out"
done
