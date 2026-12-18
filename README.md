# DotfilesConfig

本机配置的版本化副本。同步方向为 **本机配置 → 本仓库 → GitHub**。
`sync.py` 不写入本机源配置，也不会创建指向仓库的软链接。

## 已纳入

- Shell：Zsh、Bash、profile、zshenv；tmux、Vim。
- Git、GitHub CLI（不含 hosts.yml）、pip、Conda、npm、htop、Debug MCP。
- Codex：主配置、Code / Writer 配置及其本地插件目录。
- Claude：脱敏后的 settings、个人指令、自定义 agent 和选定的个人 skills；claude-work 设置。
- Antigravity (`agy`)：CLI 设置（`.gemini/antigravity-cli/settings.json`）、全局配置/插件/skills（`.gemini/config/`）、状态栏配置（`.agy-powerline/statusline.config.json`、`.local/bin/agy-statusline.sh`），以及隔离配置目录 `.agy-profiles/`（`gdrive`、`matt`、`ovlf`、`pstack`、`pstack-origin`；恢复到新机器后需在各 profile 根目录执行 `git init` 作为隔离边界）。
- `dsh` / `dst` / `dsh-remote`：`.dsh/AGENTS.md`、`.dsh-remote/AGENTS.md`、`.dsh/profiles/dsh-tui/` 与 `.dsh-remote/profiles/dsh-tui/` 的 profile 清单、`cordis.patch.yml`、`pnpm-lock.yaml`，`.dsh-tui/` 的 `settings.json` / `model.json` / `model-recents.json`，以及 `tools/dsh-remote-runtime`、`tools/dsh-remote-cli` 的 npm 清单（不含 `node_modules`、凭据、设备密钥、会话数据与 `xres/` 抓取缓存）。
- 自建 `tools/` 工具与用户服务：`tools/AGENTS.md`、`tools/agy-gdrive/`（脚本、配置、插件与模板，不含 `gdrive-lib/` 挂载点、`local-mirror/` 与 `.state/`）及对应 systemd user timer（`.config/systemd/user/agy-gdrive-autosync.{service,timer}`）、`tools/alignPstack4agy/`、`tools/fxembed-toolkit/`、`tools/gemini-mcp/`（配置与 npm 清单，不含 `node_modules`）、`tools/agy-reader/{agy-shim,agy-pair.py}`，以及 `tools/AgentsView/{agentsview-mcp,agentsview-gaps}`（不含编译二进制与 `data/`）。
- 通用 skills：`.agents/skills/`（`ast-grep`、`ast-grep-outline`）及 `.agents/.skill-lock.json`（保留历史副本）。

路径清单在 `sync-manifest.json`；最近一次选中的文件在 `.sync-index.json`。
普通文件按字节复制，Claude JSON 仅在含凭据字段时移除相应字段。
插件的 Windows 下载标记、源仓库检出和备份目录不收录。

## 更新

```bash
cd ~/dotfiles
git pull --ff-only
python3 sync.py                 # 预览
python3 sync.py --apply         # 只更新仓库副本
python3 sync.py --check         # 副本与当前源配置一致时返回 0
git diff --stat
git add .
git commit -m "Sync local configuration"
git push origin main
```

脚本不会自动提交或推送。新增配置需先加入清单；源文件缺失时保留已有仓库副本，
不会自动删除备份。目录中的软链接不会解引用上传。检查凭据后再提交。
如果源文件在同步期间被其他程序改动，脚本报错，需要重新运行。

## 私密文件与机器依赖

不收录 API key、认证 token、SSH 密钥、`.env`、登录状态、历史记录、会话、
日志、数据库、缓存、运行时自动批准记录（`.codex/rules`）或自动学习的项目内容。
Claude 设置中的认证字段仅从仓库副本移除，本机原文件不变；恢复时需另行配置认证。
扫描器检查常见密钥格式，但不能识别所有形式的秘密。

当前配置保留本机原有路径、项目信任项和端口，不自动改写为通用配置。
换机器时需检查用户名、Conda/Node 路径、代理端口及 MCP 程序。
`.bashrc` / `.profile` 引用的 `~/.config/openai/env`，
`.zshenv` 引用的 `~/.config/everadapt/server.env` 是私有依赖，必须另行准备。
Zsh Vim 插件、系统 autosuggestions、第三方 skills 和插件缓存不由同步脚本安装；
通用 skills 可根据 lock 文件重新安装。Code / Writer 本地插件则已保存实际文件。

## 恢复说明

本次同步不执行恢复。`install.sh` 是原有安装脚本，只处理 .zshrc、.tmux.conf、
.bashrc、.gitconfig，执行后会备份并替换 HOME 中的相应文件为软链接。
它不恢复完整 AI 配置。需要保留独立本机文件时不要运行它；按需手工复制选定文件，
并先处理上述私有依赖。不要将脱敏后的 Claude 设置直接覆盖到有凭据的现用配置上。
