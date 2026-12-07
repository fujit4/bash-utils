# bash-utils

Git Bash / WSL で使う bash の便利関数集。

## 使い方

`~/.bashrc` で使いたいファイルを読み込む。

```bash
source /path/to/bash-utils/clipimg.sh
```

## 関数

| ファイル | 関数 | 内容 |
|---|---|---|
| `clipimg.sh` | `clipimg [保存先]` | クリップボードの画像をPNGで保存する（PowerShell 7 優先、なければ 5.1） |
