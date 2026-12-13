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

# 使用者已核准開啟本檔，一併解除同一包內附程式的下載隔離標記，
# 免得它們各自再被 macOS 擋一次。只處理下列明確檔案、不遞迴；失敗一律略過。
for quarantined_file in \
  "$script_dir/繁中遊玩.command" \
  "$script_dir/還原並啟動.command" \
  "$script_dir/更新工具.command" \
  "$script_dir/runtime/node" \
  "$script_dir/lib/ggpk-fileops"; do
  [[ -f "$quarantined_file" ]] && /usr/bin/xattr -d com.apple.quarantine "$quarantined_file" >/dev/null 2>&1
done

exec "$node_path" "$entry_point" --restore "$@"
