# ctf_agent

`ctf_agent` 是一个按赛题工作方式设计的 Codex 项目。
设计思想：让Agent 自己搭框架，我们只需要选择框架的设计，配置mcp，选择skill。

按你已经知道的赛题信息直接启动。当前只强调两种入口：

1. 链接题
   - 典型是 `web`、`pwn`
   - 你提供 URL 或 `host:port`
2. 附件题
   - 你把题目附件放到 `challenges/`
   - 然后告诉 `CTFAgent` 题型和补充信息

也就是说，这个项目默认假设：

- 你知道题型
- 你知道是链接题还是附件题
- 你把赛题描述、hint、flag 格式之类的信息提供给 `CTFAgent`
- `CTFAgent` 直接开始解题

## 当前可用 skills

- `ctf-agent`: intake 和总调度入口
- `ctf-web`
- `ctf-pwn`
- `ctf-reverse`
- `ctf-crypto`
- `ctf-forensics`
- `ctf-osint`
- `ctf-malware`
- `ctf-misc`
- `ctf-ai-ml`
- `ctf-writeup`

## MCP 与 skills 来源

### MCP：HexStrike AI

本项目可以配合 `HexStrike AI` 这一类 MCP 服务一起使用：

- 项目地址：`0x4m4/hexstrike-ai`
- 作用：把 AI agent 连接到一组可调用的安全工具和自动化能力
- 适用场景：辅助完成 CTF、靶场、实验环境中的信息收集、HTTP 测试、目录枚举、指纹识别、漏洞验证、二进制分析、云与容器安全检查等工作

对 `ctf_agent` 来说，MCP 不是“替代解题流程”，而是“补充执行能力”：

- 当题目需要稳定地调用外部工具时，MCP 可以减少手工切换命令的成本
- 当题目已经有明确 exploit 链时，仍然应优先保留最短、最可复现的解题路径
- 对 CTF 题而言，不建议为了“用了 MCP”而额外引入无关扫描步骤

换句话说，这个仓库的默认思路仍然是：

- 先按题型选择 skill
- 先做最小必要 triage
- 再按需要调用 MCP 或本地工具

### skills 来源：ctf-skills

本项目中的 CTF skills 主要参考并吸收了 `ljagiello/ctf-skills` 的公开技能设计：

- 项目地址：`ljagiello/ctf-skills`
- 覆盖范围：`web`、`pwn`、`crypto`、`reverse`、`forensics`、`osint`、`malware`、`misc`、`ai-ml`、`writeup`
- 设计价值：把不同题型的常见思路、工具前置条件和第一轮工作流整理成可复用的 skill 入口

但这个仓库不是对上游仓库的原样镜像，而是做了本地化调整：

- 增加了以 `runs/` 为中心的工作目录约定
- 增加了 `notes.md`、`http/`、`artifacts/`、`loot/` 等落盘习惯
- 强化了“链接题 / 附件题”两种 intake 方式
- 把技能使用方式和本项目的 `AGENTS.md`、脚本、模板结合起来

因此，更准确的理解是：

- `ctf-skills` 提供了 skills 体系的公开来源和基础结构
- `ctf_agent` 在这个基础上补上了本地工作流、目录规范、题目启动方式和复现产物管理

## 目录结构

```text
ctf_agent/
├── AGENTS.md
├── .agents/skills/
├── challenges/
├── runs/
├── scripts/
├── templates/
└── docs/
```

各目录用途：

- `challenges/`: 放附件题原始文件
- `runs/`: 每道题的工作目录、notes、payload、exp、提取结果
- `scripts/`: 启动、初始化、分类、工具安装
- `templates/`: intake、notes、writeup 模板
- `.agents/skills/`: 本地 CTF skills

## 你应该怎么启动一道题

### 方式 1：链接题

适合：

- `web`
- `pwn`

你需要给出：

- 题目名称
- 题型
- 入口链接或 `host:port`
- 赛题描述
- hint
- flag 格式

最短流程：

```bash
bash scripts/start-challenge.sh baby-web ctf-web link http://target.example.com
```

或者：

```bash
bash scripts/start-challenge.sh baby-pwn-remote ctf-pwn link host.example.com:31337
```

这会自动：

- 创建 `runs/YYYYMMDD-<challenge-name>/`
- 创建 `artifacts/`、`http/`、`loot/`、`screenshots/`
- 生成或保留已有 `notes.md`
- 预填 challenge / date / category / entry mode / target

然后你直接对 Codex 说：

```text
使用 ctf-web 开始解这道题。
题目名称：baby-web
入口链接：http://target.example.com
题目描述：notes app with login and admin bot
hint：report feature may be important
flag 格式：flag{...}
请先做第一轮 recon，再给我最值得验证的漏洞路径。
```

如果是 web 链接题，建议把首轮页面抓取先固化到 run 目录：

```bash
bash scripts/web-link-recon.sh runs/YYYYMMDD-baby-web http://target.example.com
```

这个脚本默认抓取：

- `/`
- `/login`
- `/register`
- `/index`
- `/admin`
- `/robots.txt`

输出会写到 `runs/.../http/`，并生成一个 `summary.txt`，方便先确认状态码、重定向和 `Set-Cookie`。

## 一个 Web 链接题的完整使用方式

### 1. 初始化

```bash
bash scripts/start-challenge.sh baby-web ctf-web link http://target.example.com
```

### 2. 告诉 CTFAgent 赛题信息

```text
使用 ctf-web 开始解题。
题目名称：baby-web
入口链接：http://target.example.com
题目描述：一个带登录、分享和 report 功能的 notes app
hint：管理员会访问 report 链接
flag 格式：flag{...}
请先完成第一轮 recon：框架、路由、输入点、高风险 sink、最可能漏洞路径。
```

### 3. 工作产物放哪里

建议统一放到：

- `runs/YYYYMMDD-baby-web/notes.md`
- `runs/YYYYMMDD-baby-web/http/` 下的原始 HTTP 抓取
- `runs/YYYYMMDD-baby-web/artifacts/` 下的请求样例、payload、PoC
- `runs/YYYYMMDD-baby-web/loot/` 下的 token、cookie、提取结果
- `runs/YYYYMMDD-baby-web/screenshots/` 下的截图

### 4. 解出后整理 writeup

```text
使用 ctf-writeup，把 runs/YYYYMMDD-baby-web/notes.md 整理成简洁可复现的 web writeup。
```

## 一个 Pwn 链接题的完整使用方式

### 1. 初始化

```bash
bash scripts/start-challenge.sh baby-pwn-remote ctf-pwn link host.example.com:31337
```

### 2. 告诉 CTFAgent 赛题信息

```text
使用 ctf-pwn 开始解题。
题目名称：baby-pwn-remote
入口：host.example.com:31337
题目描述：一个菜单型远程服务
hint：remote uses provided libc
flag 格式：flag{...}
请先给我 ELF facts、mitigations、primitive，以及最可信的第一条利用路径。
```

如果远程题同时给了本地附件，也把附件放到 `challenges/` 下，再把路径一并告诉它。

## 方式 2：附件题

适合：

- `pwn`
- `reverse`
- `crypto`
- `forensics`
- `misc`
- 也可以是本地源码形式的 `web`

你需要做两件事：

1. 把附件放到 `challenges/<challenge-name>/`
2. 告诉 `CTFAgent` 题型和赛题信息

例如：

```text
challenges/baby-pwn/
├── chall
├── libc.so.6
└── ld-linux-x86-64.so.2
```

初始化：

```bash
bash scripts/start-challenge.sh baby-pwn ctf-pwn attachment challenges/baby-pwn
```

然后直接提问：

```text
使用 ctf-pwn 开始解题。
题目名称：baby-pwn
附件路径：challenges/baby-pwn
题目描述：本地 ELF，附带 libc 和 loader
hint：no hint
flag 格式：flag{...}
请先做第一轮 triage，再告诉我 exploit 的最短切入点。
```

## 一个附件 Web 题怎么用

例如源码题：

```text
challenges/baby-web/
├── app.py
├── templates/
└── Dockerfile
```

初始化：

```bash
bash scripts/start-challenge.sh baby-web ctf-web attachment challenges/baby-web
```

然后提问：

```text
使用 ctf-web 开始解题。
题目名称：baby-web
附件路径：challenges/baby-web
题目描述：源码题，带 Dockerfile
hint：report feature may be important
flag 格式：flag{...}
请先识别框架、入口路由、输入点和高风险 sink，再给我最可能的漏洞路径。
```

## 一个未知或混合题怎么用

如果你真的不确定题型，才使用 `ctf-agent`：

```text
使用 ctf-agent 开始解题。
题目名称：mystery
附件路径：challenges/mystery
题目描述：未知题型
hint：无
flag 格式：flag{...}
请先做 intake、triage 和路由，告诉我应该切到哪个 ctf-* skill。
```

## 推荐输入模板

你可以直接参考：

- `templates/challenge-intake.md`

建议至少给这些字段：

- Challenge name
- Category
- Entry mode
- Target
- URL or host 或 Source path
- Challenge description
- Provided hint
- Flag format

## 针对这类 Web 链接题的默认做法

在进入复杂利用前，先完成这几个机械动作：

1. 抓首页和登录相关页面，确认导航、注释、重定向、cookie。
2. 先验证最短认证路径，例如默认凭据、明显入口、隐藏路由，而不是先假设高复杂漏洞。
3. 如果浏览器或 HTTP 工具会共享状态，用干净的 `curl` 或新的 cookie jar 再确认一次。
4. 把最终生效的账号、payload、cookie 和复现命令写进 `notes.md`。

## 推荐命令

初始化 run：

```bash
bash scripts/init-run.sh <challenge-name>
```

按入口模式直接启动：

```bash
bash scripts/start-challenge.sh <name> <category> <entry-mode> <target>
```

示例：

```bash
bash scripts/start-challenge.sh baby-web ctf-web link http://target.example.com
bash scripts/start-challenge.sh baby-pwn ctf-pwn attachment challenges/baby-pwn
```

工具安装：

```bash
bash scripts/install_ctf_tools.sh all
```

## 当前设计原则

这个项目现在按你想要的方式工作：

- 已知题型优先
- 链接题和附件题分开处理
- 你提供赛题相关信息
- `CTFAgent` 直接开始解题

自动分类脚本 `scripts/classify-challenge.sh` 仍然保留，但现在只是辅助工具，不是主入口。
