# Personal Agent Workflow Skills

一套遵循**「100% 手动按需点名、零全局劫持、轻量高信噪比」**的跨客户端 Agent 工作流技能集（兼容 Claude Code、Codex、Cursor、Antigravity 及 Herdr/Orca）。

精选自 [`mattpocock/skills`](https://github.com/mattpocock/skills)、[`cursor/plugins (pstack)`](https://github.com/cursor/plugins/tree/main/pstack/skills)、[`cathrynlavery/diagram-design`](https://github.com/cathrynlavery/diagram-design)、[`janestreet/agent_skills`](https://github.com/janestreet/agent_skills) 与 [`guicortei/feynman-technique`](https://github.com/guicortei/feynman-technique)，去除外部 Issue Tracker 强绑定与跨客户端冲突，开箱即用。

---

## 日常两条最短路径

- **中小任务（单窗口闭环）**：
  `/grill` → `/implement` →（可选）`/deslop`
- **大功能 / 高风险改动（跨窗口闭环）**：
  `/grill` → `/to-spec` → *（新开干净会话）* `/implement` → `/interrogate` → `/deslop` / `/unslop`
  *（会话过长或切换客户端时随时敲 `/handoff`）*

---

## 技能清单

### `skills/productivity/`（思维与上下文）

| 命令 | 来源 | 作用 |
| :--- | :--- | :--- |
| **`/grill`** | `mattpocock/grill-me` | 动手前按决策树 Frontier 拷问需求边界与隐含假设（改名避开客户端内置 `/grill-me` 冲突） |
| `grilling` | `mattpocock/grilling` | `grill` 底层提问引擎（由 `grill` 通过相对路径直读加载） |
| **`/unslop`** | `pstack/unslop` | 按严苛编号规则清洗文档、Spec、PR 描述和注释中的 AI 腔与废话 |
| **`/handoff`** | `mattpocock/handoff` | 浓缩当前进度、已排除死胡同与下一步入口，落盘至 `.scratch/handoffs/` |

### `skills/engineering/`（构建与验证）

| 命令 | 来源 | 作用 |
| :--- | :--- | :--- |
| **`/to-spec`** | `mattpocock/to-spec` | 零重复提问，先定测试边界（Seams Before Prose），输出本地规格至 `.scratch/specs/` |
| **`/implement`** | `mattpocock/implement` | 读取本地 Spec 或当前对话，串联务实 TDD / 构建验证、自动双轴自审与提交 |
| `tdd` | `mattpocock/tdd` | 红绿循环测试规范（由 `implement` 加载，也可手动单独敲 `/tdd`） |
| `code-review` | `mattpocock/code-review` | Standards（规范+坏味道）与 Spec（需求偏差）双轴并行审查（也可单独敲 `/code-review`） |
| **`/interrogate`** | `pstack/interrogate` | 对抗式审查：派独立子 Agent 尝试攻破改动，**仅有真实运行/复现输出证明的问题才保留** |
| **`/deslop`** | `cursor/deslop` | 清洗当前分支代码 Diff 中的 AI 冗余注释、过度防御 try/catch 与类型逃逸 |

### `skills/design/`（架构与可视化设计）

| 命令 | 来源 | 作用 |
| :--- | :--- | :--- |
| **`/diagram-design`** | `cathrynlavery/diagram-design` | 出版级工程架构图、时序图、流程图等 54 种图表（单文件 HTML+SVG/PNG，支持 Mermaid/Draw.io/Excalidraw 导入重绘） |

### `skills/learning/`（深度学习与费曼理解）

| 命令 | 来源 | 作用 |
| :--- | :--- | :--- |
| **`/socratic-tutor`** | `janestreet/socratic-tutor` | 苏格拉底式一对一追问教学：诊断定级、0–5 级技能图谱、间隔复习与终局综合考核 |
| **`/feynman-technique`** | `guicortei/feynman-technique` | 费曼学习法：先讲机制再给术语、诚实类比、阶梯式深入，或反推式排查自身理解盲区 |

> `skills/in-progress/` 用于存放试验中的半成品草稿，安装脚本与插件清单默认跳过。

---

## 拉取与安装

### 1. 克隆仓库 + 软链接安装（推荐，全客户端通用 & 改文件实时生效）

```bash
git clone https://github.com/qii67/skill.git
cd skill
./scripts/install.sh
```

- 默认将 `productivity/`、`engineering/`、`design/` 与 `learning/` 下的技能拍平软链接至 `~/.agents/skills/`（Antigravity / Codex / Cursor / Herdr 共用）与 `~/.claude/skills/`（Claude Code 专用），不会触碰这两个目录里已有的其他技能。
- 常用管理命令：
  ```bash
  ./scripts/install.sh --status      # 查看软链状态
  ./scripts/install.sh --force       # 覆盖同名旧软链
  ./scripts/install.sh --uninstall   # 卸载并清理本仓库软链
  ```

### 2. 免手动管理目录（换机 / 临时环境快速拉取）

- **跨客户端 CLI 一键安装（`npx skills`）**：
  ```bash
  npx skills add qii67/skill -g
  ```
- **Claude Code 插件市场挂载**：
  在 Claude Code 中依次执行：
  ```text
  /plugin marketplace add qii67/skill
  /plugin install qii67-skills@qii67
  ```
  > 注：Claude Code 插件挂载模式下命令带命名空间前缀（如 `/qii67-skills:grill`）；若偏好直接输入短命令 `/grill`，推荐使用方式 1。

---

## 更新方式说明

1. **你自己微调规则（本机零操作）**：
   因为采用目录级软链接，直接编辑本仓库 `skills/` 下的任何 `SKILL.md` 保存后**全客户端立即生效**。仅在**新增、重命名或删除**整个技能文件夹时，重新运行一次 `./scripts/install.sh` 即可（脚本会自动清理失效旧软链并挂上新软链）。
2. **多台电脑同步你自己的改动**：
   在本仓库 `git pull` 后，若目录名未增删则自动生效；若有新增技能运行一次 `./scripts/install.sh`。
3. **跟进上游原作者仓库更新**：
   因为我们对 `to-spec`（纯本地化）、`implement`（务实 TDD + 相对路径直读）、`interrogate`（免私有配置内联）做了定制适配，请使用内置比对脚本查看上游变化，择优合入而非全量覆盖：
   ```bash
   # 查看全部 13 个技能与上游最新版的差异概览
   ./scripts/check-upstream.sh

   # 查看某一个技能（如 tdd 或 unslop）与上游的完整 diff
   ./scripts/check-upstream.sh unslop
   ```
