#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home"
unset AIBOX_ROOT
dest="$HOME/.codex"
setup() { make -s -C "$root" codex HOME="$HOME"; }
reject() {
  if setup; then
    echo '競合を検出できませんでした' >&2
    exit 1
  fi
}
check_links() {
  for file in AGENTS.override.md rules/aibox.rules; do
    [[ "$(readlink "$dest/$file")" == "$root/.codex/$file" ]]
  done
}

setup
check_links
cmp "$root/.codex/config.toml" "$dest/config.toml"
[[ ! -L "$dest/config.toml" ]]
echo local > "$dest/config.toml"
ln -s "$tmp/other" "$dest/rules/other"
mkdir -p "$dest/skills"
touch "$dest/skills/keep"
setup
[[ "$(cat "$dest/config.toml")" == local && -L "$dest/rules/other" && -f "$dest/skills/keep" ]]

export AIBOX_ROOT="$tmp/aibox"
for mode in local restore copy; do
  HOME="$tmp/$mode"
  dest="$HOME/.codex"
  mkdir -p "$dest/rules"
  for file in AGENTS.override.md rules/aibox.rules; do
    ln -s "$AIBOX_ROOT/.codex/$file" "$dest/$file"
  done
  if [[ "$mode" == local ]]; then
    echo local > "$dest/config.toml"
  else
    ln -s "$AIBOX_ROOT/.codex/config.toml" "$dest/config.toml"
    if [[ "$mode" == restore ]]; then echo restore > "$dest/config.toml.bak"; fi
  fi
  setup
  check_links
  [[ -f "$dest/config.toml" && ! -L "$dest/config.toml" ]]
  if [[ "$mode" == copy ]]; then
    cmp "$root/.codex/config.toml" "$dest/config.toml"
  else
    [[ "$(cat "$dest/config.toml")" == "$mode" ]]
  fi
done

HOME="$tmp/conflict"
dest="$HOME/.codex"
mkdir -p "$HOME" "$tmp/other"
ln -s "$tmp/other" "$dest"
reject
rm "$dest"
mkdir "$dest"
ln -s "$tmp/other" "$dest/rules"
reject
[[ -z "$(ls -A "$tmp/other")" ]]
rm "$dest/rules"
mkdir "$dest/rules"
ln -s "$tmp/other" "$dest/rules/aibox.rules"
reject
[[ ! -L "$dest/AGENTS.override.md" && ! -e "$dest/config.toml" ]]
[[ "$(readlink "$dest/rules/aibox.rules")" == "$tmp/other" ]]
echo 'codex: OK'
