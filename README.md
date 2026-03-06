# skills-zh

`anthropics/skills` 的中文翻译维护仓库（独立仓）。

## 目录结构

- `translations/`：中文翻译内容（按技能目录组织）
- `scripts/`：同步与索引脚本
- `INDEX_ZH.md`：中文索引（自动生成）

## 快速开始

1. 准备上游仓库（本地）

```bash
git clone https://github.com/anthropics/skills.git /path/to/anthropic-skills-repo
```

2. 增量同步翻译（基于 SHA-256 内容哈希）

```bash
bash scripts/update_from_upstream.sh --incremental --upstream /path/to/anthropic-skills-repo/skills
```

3. 生成索引

```bash
python3 scripts/build_index.py
```

## 说明

- 需要安装并登录 `gemini` CLI。
- 默认上游路径：`/path/to/anthropic-skills-repo/skills`（建议显式传 `--upstream`）。
- 增量状态保存在仓库根目录：`.translation-state.json`。
