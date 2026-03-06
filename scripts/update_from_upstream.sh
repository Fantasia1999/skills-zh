#!/usr/bin/env bash
set -euo pipefail

MODE="--incremental"
UPSTREAM_DEFAULT="/path/to/anthropic-skills-repo/skills"
UPSTREAM="$UPSTREAM_DEFAULT"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --full|--incremental)
      MODE="$1"; shift ;;
    --upstream)
      UPSTREAM="${2:-}"; shift 2 ;;
    *)
      echo "Usage: $0 [--incremental|--full] [--upstream <upstream_skills_dir>]"
      exit 1 ;;
  esac
done

if [[ ! -d "$UPSTREAM" ]]; then
  echo "Upstream dir not found: $UPSTREAM"
  echo "Tip: git clone https://github.com/anthropics/skills.git /path/to/anthropic-skills-repo"
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/translations"
TMP_PROMPT="/tmp/gemini_translate_prompt.txt"
mkdir -p "$OUT"

translate_one () {
  local src_md="$1"
  local rel="${src_md#$UPSTREAM/}"
  local out_md="$OUT/$rel"
  mkdir -p "$(dirname "$out_md")"

  {
    echo '你是技术文档翻译助手。请把下面英文 SKILL.md 完整翻译成简体中文，要求：'
    echo '1) 保留原有 Markdown 结构、标题层级、列表、代码块、YAML frontmatter。'
    echo '2) 专有名词和命令保留英文（例如 Claude API, MCP, Playwright, gemini 命令）。'
    echo '3) 文风准确、自然，不要删减内容。'
    echo '4) 仅输出翻译后的 Markdown，不要额外解释。'
    echo ''
    echo '--- 原文开始 ---'
    cat "$src_md"
    echo ''
    echo '--- 原文结束 ---'
  } > "$TMP_PROMPT"

  gemini --model gemini-2.5-pro "$(cat "$TMP_PROMPT")" > "$out_md"
  echo "translated: $rel"
}

count=0
while IFS= read -r -d '' f; do
  rel="${f#$UPSTREAM/}"
  out="$OUT/$rel"

  if [[ "$MODE" == "--incremental" ]]; then
    if [[ -f "$out" && "$out" -nt "$f" ]]; then
      continue
    fi
  fi

  translate_one "$f"
  count=$((count+1))
done < <(find "$UPSTREAM" -type f -name 'SKILL.md' -print0 | sort -z)

echo "done, translated files: $count, mode: $MODE"
