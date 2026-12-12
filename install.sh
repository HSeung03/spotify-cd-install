#!/bin/sh
# SpotifyCD 설치: 최신 배포판을 받아 응용 프로그램 폴더에 넣고 실행합니다.
set -eu

ZIP_URL="https://github.com/HSeung03/spotify-cd-install/releases/latest/download/SpotifyCD.zip"
DEST="${SPOTIFYCD_DEST:-/Applications}"
APP="$DEST/SpotifyCD.app"

if [ "$(uname -m)" != "arm64" ]; then
  echo "이 앱은 Apple 칩(M1 이상) 맥에서만 실행됩니다. 인텔 맥에는 설치할 수 없습니다." >&2
  exit 1
fi
major=$(sw_vers -productVersion | cut -d. -f1)
if [ "$major" -lt 14 ]; then
  echo "macOS 14 이상이 필요합니다. 지금 버전: $(sw_vers -productVersion)" >&2
  exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "SpotifyCD 내려받는 중..."
curl -fsSL "$ZIP_URL" -o "$tmp/SpotifyCD.zip"
ditto -x -k "$tmp/SpotifyCD.zip" "$tmp/out"
if [ ! -d "$tmp/out/SpotifyCD.app" ]; then
  echo "압축 파일에서 SpotifyCD.app을 찾지 못했습니다." >&2
  exit 1
fi

if [ -z "${SPOTIFYCD_DEST:-}" ] && pgrep -x SpotifyCD >/dev/null 2>&1; then
  echo "실행 중인 SpotifyCD를 종료합니다."
  osascript -e 'quit app "SpotifyCD"' >/dev/null 2>&1 || pkill -x SpotifyCD || true
  sleep 1
fi

mkdir -p "$DEST"
rm -rf "$APP"
ditto "$tmp/out/SpotifyCD.app" "$APP"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

echo "설치 완료: $APP"
if [ -z "${SPOTIFYCD_DEST:-}" ]; then
  open "$APP"
  echo "메뉴 막대에 아이콘이 생기고, 노치에 마우스를 올리면 펼쳐집니다."
  echo "처음 실행 때 뜨는 허용 창(Spotify 제어 등)은 '허용'을 누르세요."
fi
