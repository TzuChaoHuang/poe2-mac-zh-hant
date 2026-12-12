#!/bin/zsh

script_dir=${0:A:h}
node_path="$script_dir/runtime/node"
entry_point="$script_dir/apply.mjs"

if [[ $OSTYPE != darwin* ||
      ( $CPUTYPE != arm64 && $(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null) != 1 ) ]]; then
  print -u2 -- '此工具適用於搭載 Apple Silicon（M 系列晶片）的 Mac。'
  exit 1
fi

if [[ ! -f "$node_path" || ! -x "$node_path" || ! -f "$entry_point" || ! -r "$entry_point" ]]; then
  print -u2 -- '缺少程式檔案或執行權限。請重新解壓縮整個壓縮檔，再從資料夾內開啟此檔。'
  exit 1
fi

exec "$node_path" "$entry_point" --restore "$@"
