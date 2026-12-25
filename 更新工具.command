#!/bin/zsh

# 從 GitHub Releases 下載最新版，就地更新本資料夾的工具檔。
# 只有執行本檔時才會連網；只會新增或覆蓋新版內含的檔案，不刪除、不搬移其他檔案。
# POE2_ZH_UPDATE_URL 可覆寫下載網址（僅供測試）。

script_dir=${0:A:h}
update_url=${POE2_ZH_UPDATE_URL:-https://github.com/TzuChaoHuang/poe2-mac-zh-hant/releases/download/v1.0.3-filter-trial.2/PoE2-Mac-ZhHant.zip}

work_dir=''
staged_files=()

cleanup() {
  local f
  for f in "${staged_files[@]}"; do
    [[ -n "$f" ]] && /bin/rm -f -- "$f"
  done
  if [[ -n "$work_dir" && "$work_dir" == "$script_dir"/.poe2-update.* ]]; then
    /bin/rm -rf -- "$work_dir"
  fi
}

trap cleanup EXIT
trap 'exit 130' INT TERM HUP

# 解除本工具 5 個會被執行的檔案的下載隔離標記（明確路徑、非遞迴、失敗一律略過）。
clear_quarantine() {
  local f
  for f in \
    "$script_dir/繁中遊玩.command" \
    "$script_dir/還原並啟動.command" \
    "$script_dir/更新工具.command" \
    "$script_dir/runtime/node" \
    "$script_dir/lib/ggpk-fileops"; do
    [[ -f "$f" ]] && /usr/bin/xattr -d com.apple.quarantine "$f" >/dev/null 2>&1
  done
  return 0
}

bad_download() {
  print -u2 -- '下載到的檔案不完整或格式不符，未做任何變更。'
  print -u2 -- "原因：$1"
  return 1
}

main() {
  if [[ $OSTYPE != darwin* ||
        ( $CPUTYPE != arm64 && $(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null) != 1 ) ]]; then
    print -u2 -- '此工具適用於搭載 Apple Silicon（M 系列晶片）的 Mac。'
    return 1
  fi

  # 防呆：只准在工具資料夾內執行，免得單獨搬到別處時把整包寫進去、覆蓋無關檔案。
  if [[ ! -f "$script_dir/apply.mjs" || -L "$script_dir/apply.mjs" ]]; then
    print -u2 -- '這個資料夾看起來不是工具資料夾（找不到 apply.mjs）。請把「更新工具.command」放回工具資料夾再執行，或重新下載完整 ZIP。未做任何變更。'
    return 1
  fi

  # 使用者可能先核准開啟本檔：一進來就解除同一包內附程式的隔離標記，之後不論走哪條路徑結束都已處理。
  clear_quarantine

  local ps_out
  # 指定 UTF-8，ps 才不會把路徑裡的中文字轉成跳脫字元而比對不到。
  ps_out=$(LC_ALL=en_US.UTF-8 /bin/ps -axo command= 2>/dev/null)
  if [[ "$ps_out" == *"$script_dir/apply.mjs"* ]]; then
    print -- '偵測到本資料夾的工具正在執行。請等它跑完（或關閉後）再執行更新工具。未做任何變更。'
    return 1
  fi

  work_dir=$(/usr/bin/mktemp -d "$script_dir/.poe2-update.XXXXXX") || {
    print -u2 -- '無法在本資料夾建立暫存目錄（資料夾唯讀或空間不足？），未做任何變更。'
    return 1
  }

  local zip_file="$work_dir/download.zip"
  local extract_dir="$work_dir/extract"
  /bin/mkdir -p "$extract_dir" || { print -u2 -- '無法建立暫存目錄，未做任何變更。'; return 1; }

  print -- '正在從 GitHub 下載最新版…'
  local -a curl_opts
  curl_opts=(--fail --location --proto '=https,file' --proto-redir '=https' --retry 2 --show-error --output "$zip_file" --dump-header "$work_dir/headers.txt" --write-out '%{url_effective}')
  if [[ -t 2 ]]; then curl_opts+=(--progress-bar); else curl_opts+=(--silent); fi
  local effective_url
  effective_url=$(/usr/bin/curl "${curl_opts[@]}" "$update_url")
  if (( $? != 0 )) || [[ ! -s "$zip_file" ]]; then
    print -u2 -- '下載失敗，請檢查網路連線後再試一次。未做任何變更。'
    return 1
  fi

  # 顯示用版本：從 /releases/download/<tag>/ 解析；解析不到就顯示「最新版」。
  # GitHub 會再轉址到 CDN，最終網址不含 tag，所以最終網址沒有時改看轉址過程的 Location 標頭。
  local version='最新版' release_url=$effective_url header_line
  if [[ "$release_url" != */releases/download/*/* && -f "$work_dir/headers.txt" ]]; then
    while IFS= read -r header_line; do
      header_line=${header_line%$'\r'}
      if [[ "${header_line:l}" == location:* && "$header_line" == */releases/download/*/* ]]; then
        release_url=${header_line#*: }
        break
      fi
    done < "$work_dir/headers.txt"
  fi
  if [[ "$release_url" == */releases/download/*/* ]]; then
    local tag=${${release_url#*/releases/download/}%%/*}
    [[ "$tag" =~ '^[A-Za-z0-9][A-Za-z0-9._-]*$' ]] && version=$tag
  fi

  /usr/bin/ditto -x -k "$zip_file" "$extract_dir" >/dev/null 2>&1 ||
    { bad_download '無法解開 ZIP'; return 1; }

  # 驗證：恰好一個頂層資料夾
  local -a top_entries
  top_entries=( "$extract_dir"/*(ND) )
  if (( ${#top_entries} != 1 )) || [[ ! -d "${top_entries[1]}" || -L "${top_entries[1]}" ]]; then
    bad_download '頂層內容不是單一資料夾'; return 1
  fi
  local root=${top_entries[1]}

  # 驗證：不含 symlink 或其他特殊檔案
  local odd
  odd=$(/usr/bin/find "$root" -not -type f -not -type d -print -quit 2>/dev/null)
  if [[ -n "$odd" ]]; then
    bad_download '內容含有符號連結或特殊檔案'; return 1
  fi

  # 驗證：必要檔案與執行權限
  local rel
  for rel in 繁中遊玩.command 還原並啟動.command apply.mjs runtime/node lib/ggpk-fileops; do
    if [[ ! -f "$root/$rel" || -L "$root/$rel" ]]; then
      bad_download "缺少 $rel"; return 1
    fi
  done
  for rel in 繁中遊玩.command 還原並啟動.command runtime/node lib/ggpk-fileops; do
    if [[ ! -x "$root/$rel" ]]; then
      bad_download "$rel 沒有執行權限"; return 1
    fi
  done
  if ! "$root/runtime/node" --check "$root/apply.mjs" >/dev/null 2>&1; then
    bad_download '新版無法在本機執行'; return 1
  fi

  # 新版所有一般檔案的相對路徑；更新工具.command 放最後替換。
  local -a all_files rels
  local f
  all_files=( "$root"/**/*(ND.) )
  for f in "${all_files[@]}"; do
    rel=${f#$root/}
    [[ "$rel" == 更新工具.command ]] && continue
    rels+=("$rel")
  done
  rels=( "${(@o)rels}" )
  [[ -f "$root/更新工具.command" ]] && rels+=(更新工具.command)

  # 預檢：目標必須是一般檔案（非資料夾、非 symlink），上層路徑必須是資料夾（非 symlink）。
  local target dir_rel part walk
  for rel in "${rels[@]}"; do
    target="$script_dir/$rel"
    if [[ -e "$target" || -L "$target" ]]; then
      if [[ -L "$target" || ! -f "$target" ]]; then
        print -u2 -- "預檢失敗：$rel 在本資料夾已存在，但不是一般檔案。為避免弄壞您的檔案，未做任何變更。"
        return 1
      fi
    fi
    dir_rel=${rel:h}
    if [[ "$dir_rel" != . ]]; then
      walk=$script_dir
      for part in ${(s:/:)dir_rel}; do
        walk="$walk/$part"
        if [[ -e "$walk" || -L "$walk" ]]; then
          if [[ -L "$walk" || ! -d "$walk" ]]; then
            print -u2 -- "預檢失敗：${walk#$script_dir/} 已存在，但不是資料夾。為避免弄壞您的檔案，未做任何變更。"
            return 1
          fi
        else
          break
        fi
      done
    fi
  done

  # 已是最新版？
  local same=1 new_x old_x
  for rel in "${rels[@]}"; do
    target="$script_dir/$rel"
    if [[ ! -f "$target" ]] || ! /usr/bin/cmp -s "$root/$rel" "$target"; then
      same=0
      break
    fi
    new_x=0; old_x=0
    [[ -x "$root/$rel" ]] && new_x=1
    [[ -x "$target" ]] && old_x=1
    if [[ $new_x != $old_x ]]; then
      same=0
      break
    fi
  done
  if (( same )); then
    print -- "已是最新版（$version），未做任何變更。"
    return 0
  fi

  # 逐檔替換：先複製到目標同資料夾的暫存檔，再 rename 蓋過目標。
  print -- "正在更新到 $version…"
  local staged dir
  for rel in "${rels[@]}"; do
    target="$script_dir/$rel"
    dir=${target:h}
    if ! /bin/mkdir -p "$dir"; then
      print -u2 -- "更新失敗：無法建立資料夾 ${dir#$script_dir/}。請再執行一次更新工具，或重新下載完整 ZIP。"
      return 1
    fi
    staged=$(/usr/bin/mktemp "$dir/.poe2-new.XXXXXX") || {
      print -u2 -- "更新失敗：$rel（無法建立暫存檔）。請再執行一次更新工具，或重新下載完整 ZIP。"
      return 1
    }
    staged_files+=("$staged")
    if ! /bin/cp -p "$root/$rel" "$staged" || ! /bin/mv -f "$staged" "$target"; then
      print -u2 -- "更新失敗：$rel。請再執行一次更新工具，或重新下載完整 ZIP。"
      return 1
    fi
    staged_files=( "${(@)staged_files:#$staged}" )
  done

  clear_quarantine
  print -- "已更新到 $version。之後照常雙擊「繁中遊玩.command」。"
  return 0
}

{ main "$@"; exit $? }
