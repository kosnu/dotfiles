#!/usr/bin/env bash
set -euo pipefail

src="$(cd "$(dirname "$0")/.." && pwd)/.codex"
dest="${HOME:?}/.codex"
links=(AGENTS.override.md rules/aibox.rules)

fail() {
  echo "Codex の設定を変更できません: $1" >&2
  exit 1
}

# 指定された旧 checkout の同名リンクだけを移行する。リンク切れも対象。
legacy_link() {
  [[ -n ${AIBOX_ROOT:-} && -L "$dest/$1" && "$(readlink "$dest/$1")" == "$AIBOX_ROOT/.codex/$1" ]]
}

for dir in "$dest" "$dest/rules"; do
  [[ ! -L "$dir" && ( ! -e "$dir" || -d "$dir" ) ]] || fail "$dir"
done
for file in "${links[@]}" config.toml; do
  [[ -f "$src/$file" ]] || fail "$src/$file"
  target="$dest/$file"
  if [[ -L "$target" ]]; then
    if [[ "$file" != config.toml && "$(readlink "$target")" == "$src/$file" ]]; then
      continue
    fi
    legacy_link "$file" || fail "$target"
  elif [[ -e "$target" ]]; then
    [[ "$file" == config.toml && -f "$target" ]] || fail "$target"
  fi
done

config="$dest/config.toml"
backup="$config.bak"
if [[ -L "$config" && ( -e "$backup" || -L "$backup" ) ]]; then
  [[ -f "$backup" && ! -L "$backup" ]] || fail "$backup"
fi

mkdir -p "$dest/rules"
if legacy_link config.toml; then
  if [[ -f "$backup" ]]; then
    mv -f "$backup" "$config"
  else
    rm "$config"
  fi
fi
if [[ ! -e "$config" ]]; then
  (umask 077; cp "$src/config.toml" "$config")
fi
for file in "${links[@]}"; do
  if legacy_link "$file"; then
    rm "$dest/$file"
  fi
  if [[ ! -L "$dest/$file" ]]; then
    ln -s "$src/$file" "$dest/$file"
  fi
done
