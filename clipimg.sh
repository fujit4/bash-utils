# shellcheck shell=bash
# クリップボードの画像をPNGで保存する (Git Bash / WSL 共通)
#
# 読み込み: ~/.bashrc に次の1行を追加する
#   source /path/to/bash-utils/clipimg.sh
#
# 使い方: clipimg [保存先]
#   省略        → ./YYYYmmdd-HHMMSS.png
#   フォルダ    → フォルダ/YYYYmmdd-HHMMSS.png
#   ファイル名  → そのファイル名 (既存なら中止)
clipimg() {
  local name out ps win dir
  name="$(date +%Y%m%d-%H%M%S).png"
  out="${1:-$name}"

  # フォルダが指定されたら、その中に日時の名前で保存する
  if [ -d "$out" ]; then
    out="${out%/}/$name"
  fi

  # 既存ファイルは上書きも削除もしない
  if [ -e "$out" ]; then
    echo "すでに存在します: $out" >&2
    return 1
  fi

  # 保存先のフォルダがなければ中止 (打ち間違いでフォルダが作られるのを防ぐ)
  dir=$(dirname "$out")
  if [ ! -d "$dir" ]; then
    echo "フォルダがありません: $dir" >&2
    return 1
  fi

  # PowerShell 7 を優先し、なければ 5.1 を使う
  if command -v pwsh.exe >/dev/null; then
    ps=pwsh.exe
  else
    ps=powershell.exe
  fi

  # Windows 形式のパスに変換 (Git Bash は cygpath、WSL は wslpath)
  if command -v cygpath >/dev/null; then
    win=$(cygpath -wa "$out")
  else
    # wslpath は存在するファイルしか変換できないので空ファイルを作る
    touch "$out" && win=$(wslpath -w "$(realpath "$out")") || return 1
  fi

  # PowerShell の '...' 内では ' を '' と書く必要がある
  win=${win//\'/\'\'}

  # 終了コード: 0=保存成功, 2=画像なし, 3=保存失敗
  "$ps" -NoProfile -Sta -Command "
    Add-Type -AssemblyName System.Windows.Forms,System.Drawing
    \$img = [Windows.Forms.Clipboard]::GetImage()
    if (-not \$img) { exit 2 }
    try { \$img.Save('$win', [Drawing.Imaging.ImageFormat]::Png) } catch { exit 3 }
    exit 0
  "
  local rc=$?
  if [ $rc -ne 0 ]; then
    case $rc in
      2) echo 'クリップボードに画像がありません' >&2 ;;
      *) echo "保存に失敗しました: $out" >&2 ;;
    esac
    # 消すのは自分で作った空ファイルだけ (サイズ0のときのみ)
    [ -f "$out" ] && [ ! -s "$out" ] && rm -f "$out"
    return 1
  fi
  echo "$out"
}
