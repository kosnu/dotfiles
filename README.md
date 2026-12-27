# dotfiles

macOS 向けのシェル・Git・Vim・Starship・Codex の設定です。

## セットアップ

Git・make・Homebrew を用意し、リポジトリのルートで実行します。

```sh
make init_zsh       # Brewfile のパッケージを導入
make symbolic_link # ホームディレクトリに設定をリンク
```

既存の設定は上書きせずに停止します。内容を確認して退避後、再実行してください。
設定を読み込むには、新しいターミナルを開きます。

mise を使う場合は `~/.local/bin/mise` に導入し、新しいターミナルで `mise install` を実行します。Starship・Google Cloud SDK・Vite+ は必要に応じて別途導入します。

## Codex のセットアップ

Codex を使う場合は[個人向けの指示](.codex/AGENTS.override.md)と[コマンドの許可ルール](.codex/rules/aibox.rules)を確認し、初回に `make codex` を実行します。
この2ファイルを `~/.codex/` 以下の同じ位置にリンクします。`config.toml` は初回のみコピーし、既存の通常ファイルや他のルール、スキルはそのまま残します。

### aibox からの移行

dotfiles の更新後、aibox から設定が削除される前に、このリポジトリのルートで次を実行します。
`AIBOX_ROOT` は旧リンクが指す aibox の絶対パスに合わせてください。

```sh
AIBOX_ROOT="$HOME/dev/github.com/kosnu/aibox" make codex
readlink ~/.codex/AGENTS.override.md
readlink ~/.codex/rules/aibox.rules
```

両方の参照先が dotfiles 内の `.codex/` になったことを確認します。
旧 `config.toml` へのリンクは、通常ファイルの `config.toml.bak` があれば復元し、なければ初期設定をコピーします。
想定外のリンクや競合は変更前に停止します。共有スキルの導入は [aibox](https://github.com/kosnu/aibox) を参照してください。

## 設定の更新

このリポジトリ内の設定ファイルを直接編集します。

- シェルの操作・補完は [.zshrc](.zshrc)、プロンプトは [starship.toml](starship.toml)。
- 言語ランタイム・CLI のバージョンは [mise の設定](.config/mise/config.toml)。変更後に `mise install` を実行します。同じ CLI の `npm install -g` との重複は避けます。
- Homebrew のパッケージは [Brewfile](Brewfile)。変更後に `make init_zsh` を実行します。

通常の `node` は mise、`vp node` は Vite+ 側の設定に従います。

## ブランチの整理

GitHub リポジトリ内で、マージ済みのローカルブランチを整理できます。`gh` の認証と、GitHub を指す `origin` が必要です。

```sh
gitcleanbr --dry-run # 削除候補を確認
gitcleanbr           # 確認後に削除
```

現在のブランチ・既定ブランチ・`main`・`master`・`production`・worktree で使用中のブランチは対象外です。`origin` の最新コミットを照会し、Git の履歴上で既定ブランチにマージ済みのものだけを対象にします。PR 照会は行わず、squash マージだけでは削除対象になりません。実行中の処理は標準エラー出力に表示します。

## 変更後の確認

`make test` でシェル構文・補完・ブランチ削除・リンク作成・一時ホームでの Codex 移行を検証します。
