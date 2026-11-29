#!/bin/bash
# 和音修改 · macOS 启动器
# 用 mkxp-z 原生运行本目录下的 Pokemon_Consonancia_1.2_orig（不需要 Wine）
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="$HERE/mkxp-z.app/Contents/MacOS/Z-universal"
LOG="$HERE/.runtime/mkxp_run.log"
mkdir -p "$HERE/.runtime"

if [ ! -x "$APP" ]; then
  echo "找不到 mkxp-z：$APP" >&2
  echo "把 mkxp-z.app 放在本目录（和 Pokemon_Consonancia_1.2_orig 同级）即可。" >&2
  exit 1
fi
# 确保 .app 内的 Game 指向游戏目录
LINK="$HERE/mkxp-z.app/Contents/Game"
if [ ! -e "$LINK" ]; then
  ln -s "../../Pokemon_Consonancia_1.2_orig" "$LINK"
fi

echo "启动中…（日志：$LOG）关闭窗口即可退出。"
exec "$APP" >"$LOG" 2>&1
