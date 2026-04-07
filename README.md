# ctf_agent

`ctf_agent` 是一个面向本地 CTF 题目的 Codex 项目骨架，核心思路是：

- 用 `ctf-agent` 做第一轮 triage 和分类
- 把题目路由到更窄的 `ctf-*` skill
- 在 `runs/` 里保留可复现的 notes、payload、exp 和 writeup

这个仓库现在不只是 `web` 和 `pwn` 两个 skill，而是引入了上游 `~/agent/ctf-skills` 的整套高质量 CTF skills，并保留了项目自己的目录规范和工作流。

## 当前内置 skills

- `ctf-agent`: 总入口，负责 triage 和路由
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

## 目录结构

```text
ctf_agent/
├── AGENTS.md
├── .agents/skills/
│   ├── ctf-agent/
│   ├── ctf-web/
│   ├── ctf-pwn/
│   ├── ctf-reverse/
│   ├── ctf-crypto/
│   ├── ctf-forensics/
│   ├── ctf-osint/
│   ├── ctf-malware/
│   ├── ctf-misc/
│   ├── ctf-ai-ml/
│   └── ctf-writeup/
├── challenges/
├── runs/
├── scripts/
├── templates/
├── prompts/
└── docs/
```

各目录用途：

- `challenges/`: 原始题目附件、源码、ELF、容器、流量包
- `runs/`: 每次解题的工作目录
- `scripts/`: 初始化、分类、工具安装
- `templates/`: notes / writeup 模板
- `.agents/skills/`: 当前项目可用的本地 CTF skills
- `AGENTS.md`: 当前仓库的项目级行为约束

## 典型使用流程

标准流程：

1. 把题目放进 `challenges/`
2. 创建一个新的 run 目录
3. 分类题型
4. 如果题型不确定，先用 `ctf-agent`
5. 确定题型后切到更窄的 `ctf-*` skill
6. 把关键记录写进 `runs/.../notes.md`
7. 解出后整理 writeup，必要时调用 `ctf-writeup`

最常用命令：

```bash
bash scripts/init-run.sh <challenge-name>
bash scripts/classify-challenge.sh <challenge-path>
```

如果你想一次性装常见工具：

```bash
bash scripts/install_ctf_tools.sh all
```

只想装某一组工具：

```bash
bash scripts/install_ctf_tools.sh python
bash scripts/install_ctf_tools.sh apt
bash scripts/install_ctf_tools.sh go
```

## 一个 Web 题怎么用

假设你拿到一个 Web 题目录：

```text
challenges/baby-web/
├── app.py
├── templates/
└── Dockerfile
```

### 1. 创建 run 目录

```bash
bash scripts/init-run.sh baby-web
```

例如会生成：

```text
runs/20260407-baby-web/
└── notes.md
```

### 2. 分类

```bash
bash scripts/classify-challenge.sh challenges/baby-web
```

通常会输出：

```text
ctf-web
```

### 3. 先用 `ctf-agent` 或直接用 `ctf-web`

如果题型已经很明显，直接提问：

```text
使用 ctf-web 分析 challenges/baby-web。先做第一轮 recon：识别框架、入口路由、输入点和高风险 sink，再告诉我最值得验证的漏洞路径。
```

如果题型还不完全确定，可以先这样：

```text
使用 ctf-agent 分析 challenges/baby-web，先 triage 并确定它应该切到哪个 ctf-* skill，再给我前三个最值得验证的方向。
```

### 4. notes 里应该记录什么

建议把这些内容写到 `runs/20260407-baby-web/notes.md`：

- 技术栈
- 入口路由
- 用户输入点
- 鉴权逻辑
- 高风险 sink
- 当前 exploit hypothesis
- 验证命令和验证结果

### 5. 解出来后整理 writeup

参考：

- `templates/web-writeup.md`

或者直接让 Codex 使用：

```text
使用 ctf-writeup，把 runs/20260407-baby-web/notes.md 整理成简洁可复现的 web writeup。
```

## 一个 Pwn 题怎么用

假设目录如下：

```text
challenges/baby-pwn/
├── chall
├── libc.so.6
└── ld-linux-x86-64.so.2
```

### 1. 创建 run 目录

```bash
bash scripts/init-run.sh baby-pwn
```

### 2. 分类

```bash
bash scripts/classify-challenge.sh challenges/baby-pwn
```

通常会输出：

```text
ctf-pwn
```

### 3. 直接让 Codex 进入 pwn 流程

```text
使用 ctf-pwn 分析 challenges/baby-pwn。先给我 ELF facts、mitigations、输入输出 primitive，以及第一条最可信的利用路径。
```

如果你还没确认它是 pwn 还是 reverse：

```text
使用 ctf-agent 分析 challenges/baby-pwn，先判断这是应该走 ctf-pwn 还是 ctf-reverse，再给我理由。
```

### 4. notes 里建议记录

- `file` / `checksec` 结论
- 是否存在 `win`
- 是否需要 leak
- 当前 primitive
- libc / loader 假设
- payload 构造
- exp 片段

### 5. 最后整理 writeup

参考：

- `templates/pwn-writeup.md`

或者直接让 Codex 使用：

```text
使用 ctf-writeup，把 runs/20260407-baby-pwn/notes.md 整理成简洁可复现的 pwn writeup。
```

## 一个未知题型怎么用

这是现在最推荐的入口。

假设你拿到的是一个混合附件，或者你根本不确定题型：

```text
使用 ctf-agent 分析 challenges/unknown，先做第一轮 triage、判断主类别，并告诉我应该切到哪个 ctf-* skill。
```

这类问题适合先让 `ctf-agent` 做：

- 文件和目录盘点
- 题型判断
- 初始假设
- 跨题型 pivot 建议

等类别明确后，再切到具体 skill。

## 推荐提问方式

最有效的方式不是“帮我做题”，而是明确当前阶段。

例如：

```text
使用 ctf-agent 分析 challenges/mystery，先做 triage 和路由，不要直接深挖。
```

```text
使用 ctf-web 分析 challenges/notes-app，只做源码级 recon，不要先 fuzz。
```

```text
使用 ctf-pwn 分析 challenges/rop101，先判断第一步应该 leak 还是直接 ret2win。
```

```text
使用 ctf-reverse 分析 challenges/vm-crackme，先识别架构、语言和关键校验逻辑。
```

```text
使用 ctf-crypto 分析 challenges/rsa-oracle，把题目先归类到具体攻击面，不要直接暴力。
```

## 当前项目特点

- 本地优先，适合处理本地附件、源码、ELF、流量包、镜像和明确给出的 CTF 端点
- skill 内容已经对齐到 `~/agent/ctf-skills` 的高质量版本
- 项目保留了自己的 `AGENTS.md`、`runs/`、`templates/`、`scripts/` 工作流
- `ctf-agent` 现在承担调度入口角色，而不是一个简化版的总 skill

## 当前保留内容

原来本地手写的简化版 skills 没有直接删掉，已经备份在：

```text
.agents/skills/.backup-20260407/
```

如果你想回滚，或者对比新旧设计，可以直接查看那里。
