# kataza-code-skill · v0.3.1

**Codex 专用复杂代码实现增强插件。** 与 [Matt Pocock Skills](https://github.com/mattpocock/skills) 并列安装；Matt 负责主工程方法，Kataza 只补足复杂实现时的流程拆解、源码检索、来源驱动编码与实现后决策交接。

## 主要 Skills（手动触发；需要 `code` profile）

```text
$kataza-code-skill:clarify-the-implementation-flow
$kataza-code-skill:search-for-implementation
$kataza-code-skill:code-with-information
$kataza-code-skill:implementation-handoff
```

前三项是**可选实现手段**，不是要求每个任务完成文档的流水线；默认不更新 Domain、Glossary 或 ADR。第四项只在复杂实现完成后筛选长期决策，交给 **Matt Pocock 的 `domain-modeling`** 独立决定是否持久化。没有候选也合法。

专业 Skill：`go-backend`、`ml-experiment`、`research-code`、`container-stack`（调用时亦需加 `$kataza-code-skill:` 前缀）。

## 与 Matt Pocock 的分工

| Matt Pocock (主插件) | Kataza (增强插件) |
|---|---|
| `ask-matt`, `grill-with-docs`, `to-spec`, `to-tickets` | `clarify-the-implementation-flow` 负责实现模块和技术选择 |
| `research` (通用可信研究) | `search-for-implementation` 负责精确检索源码、复用决策和来源缓存 |
| `implement`, `tdd`, `code-review`, `pr` | `code-with-information` 负责按资料实施；使用 Matt 的质量纪律而非复制这些 Skill |
| `domain-modeling` 决定写入 `CONTEXT.md` / ADR | `implementation-handoff` 在实现后转交**候选** |
| `handoff` (新会话上下文续接) | **不是** Kataza 的实现决策交接 |

Matt 官方仓库：https://github.com/mattpocock/skills 。无需把其源代码复制进 Kataza 插件。Matt 最新文档可能变化，以本地已安装版本为准。

## 包结构

```text
kataza-code-skill/
  .codex-plugin/plugin.json  # Codex 的权威入口
  plugin.json                # 保留的便携描述，和权威入口同步
  skills/                    # 8 个 Skill
  references/                # 工作资料/决策转交规范
  docs/                      # 安装、profile、工作流、迁移
  examples/                  # Marketplace、profile 示例
  scripts/validate_plugin.py
  tests/
```

## 安装及校验

- 从 ZIP 解压到独立本地目录；阅读 `docs/installation.md`，或使用 companion 的 Marketplace-ready ZIP。
- 先安装 Matt：`codex plugin marketplace add mattpocock/skills`，`codex plugin add mattpocock-skills@mattpocock`（需要支持 plugin 子命令的 Codex 版本）。
- 把 Kataza 默认关闭，仅在 `~/.codex/code.config.toml` 中显式启用，参见 `docs/code-profile-only.md`。
- 校验：`python3 scripts/validate_plugin.py && python3 -m unittest discover -s tests -v`。

这些是安装与静态验证说明；不代表已在你的机器上执行过安装或跨插件运行时验证。
