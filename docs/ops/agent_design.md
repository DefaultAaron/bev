# 代理与钩子设计 (agent_design.md)

本项目承袭 `../traffic-light/` 与 `../calibration/` 的代理 + 钩子工作模式,核心思路:
**专门化代理负责具体角色,跨代理对抗循环保障关键交付物质量,钩子在工具调用层强制执行
流程门禁**。本文档是设计共识(入仓);实现 = 本机 `.claude/` 配置(per-machine / gitignored)。

## 一、设计原则

1. **代理 = 角色 × 触发 × I/O**:每个代理职责单一、触发明确、输入输出可审计。
2. **三方并行调研**:任何调研类任务(选型、综述、related-work、决策依据收集)必须由
   **CC(主代理)+ `codex-researcher` + `gemini-researcher`** 三方独立并行进行,主代理整合,
   差异作为整合阶段的显式问题。这对本项目的 OSS-first 选型(选哪个 BEV 检测器 / 转换路径 /
   导出链)是核心机制。
3. **迭代式对抗循环**:高风险交付物的反方评审**不是一次性**,而是"草拟 → 评审 → 修订 →
   再评审"循环,直到**所有评审方**(全部相关 conflictor +(若涉及调研)三位 researcher)
   显式输出 `VERDICT: AGREED` 才视为可交付。**草拟者(主代理)本身不发 `VERDICT:`**。硬上限
   5 轮,触顶升级用户裁决。
4. **钩子做硬门禁**:易遗忘的流程步骤(覆盖率检查、知识图谱更新)由 `.claude/hooks/` 在
   `PreToolUse` / `PostToolUse` 阶段强制触发。
5. **per-machine 配置**:`.claude/` 整个目录 gitignored;设计文档(本文件 + team_roster +
   round_template)入仓。

## 二、代理角色

完整名册见 [`team_roster.md`](./team_roster.md)。本节只记设计要点:

- **直接复用 traffic-light(小幅适配领域)**:C1-C4 conflictor / pm-planner、D3 doc-manager、
  D4 script-maintainer、D2 paper-researcher。复用时**必须**在每个 conflictor 提示词末尾追加
  `VERDICT: AGREED|REVISE` 强制输出格式(traffic-light 原版未强制 —— calibration 设计已指出此缺口,
  本仓库的 C1/C2/C3 已补)。
- **承袭 calibration 增强(新建)**:E1 codex-researcher、E2 gemini-researcher、E3 oss-tool-vetter
  —— 三方并行调研的两个引擎侧 + OSS 选型角色。`gemini-researcher` 钉 `gemini-3.1-pro-preview`。
- **本项目专属适配**:D1 `bev-reviewer`(替代 traffic-light 的 `demo-reviewer`)—— 评审对象从
  "demo 视频 (run × engine)" 改为"已评估 run (model × run_id) 的 metrics.json 定量 + viz 定性",
  ledger schema 与 `check_bev_coverage.py` 共用。

## 三、钩子设计

### `.claude/hooks/graphify_auto_update.py`(PostToolUse)

每次 Write/Edit/MultiEdit 命中代码文件(`.py` / `.cpp` / `.cc` / `.h` / `.hpp` / `.c` / `.sh`)后,
异步触发 `graphify update .` 刷新 AST。25s 超时,`.graphifyignore` 不存在则跳过(防止 nuScenes
落地 `data/` 后意外吸入百万级文件)。完整重抽取仍走 `/graphify` skill。

### Bash 工具的 graphify 上下文提醒(PreToolUse)

`grep` / `find` / `fd` 等命令调用前,若 `graphify-out/graph.json` 存在,提醒先读
`graphify-out/GRAPH_REPORT.md` 看 god nodes 再做原始文件搜索。

### `.claude/hooks/check_bev_coverage.py`(PreToolUse)

类比 traffic-light `check_demo_coverage.py` / calibration `check_calibration_coverage.py`,对
`docs/reports/phase_*.md` 的 Write/Edit 做门禁:

- **review target** = `runs/<model>/<run_id>/` 中存在 `metrics.json`(已评估)的 run。
- 三态:`never`(无 ledger 条目)/ `stale`(metrics.json 的 size_bytes/mtime 与 ledger 不符,
  重训/重评过)/ `current`(匹配)。
- 当存在 never / stale 时**阻断**报告写入,打印按 (model/run_id) 分组的表 + per-model rollup +
  应对步骤。
- 应对:① 把表面呈现给用户;② 用户逐 run 决定"现在评审 vs 推迟";③ 分派 `bev-reviewer` 处理
  选中路径;④ 重试 Write(钩子用更新后 ledger 重算)。
- **绕过审计**:`runs/_review/.gate_override` 一次性 sentinel,消耗后**必须**追加一行
  `runs/_review/bypass_log.csv`;phase 报告 coverage-gaps 章节列出所有 deferral。
- **触发条件**:**从第一个评估 run 起立即启用**(最早期工件经验最少、错误风险最大,正需门禁
  保护)。最小 ledger schema 接受单条目;`bev-reviewer` 写入的 size/mtime 必须取自 metrics.json
  本身,否则门禁永不放行。

## 四、迭代式对抗循环(核心机制)

**关键原则:循环到所有参与代理都明确同意,而不是一次评审就结束。**

### 通用循环结构

```
[阶段 0] 调研(若适用)
  └─ 三方并行:CC ∥ codex-researcher ∥ gemini-researcher
     → 主代理整合 + 显式列出三方分歧 + 裁决

[阶段 1] 草拟
  └─ 主代理基于整合调研写出 v0 draft

[阶段 2] 迭代对抗(循环体,最多 5 轮)
  while True:
      → 相关 conflictor 评审(plan / report / review,可并行多人)
      → 每位末尾给出 `VERDICT: AGREED` 或 `VERDICT: REVISE — <理由>`
      if 所有 conflictor 都 AGREED: break
      else: 主代理按 REVISE 理由修订 → v(n+1) → 下一轮
      if 轮次 ≥ 5: 升级用户(ROUND_5_ESCALATION 模板)

[阶段 3] researchers 复核(仅调研类任务)
  └─ 终稿回送三位 researcher,确认其原始调研未被错引/误解
     → 任一仍有具体问题 → 退回阶段 1(算新一轮)
     → 全部 AGREED → 交付

[阶段 4] 交付
```

`VERDICT:` 行是结构化标记,主代理正则匹配判断循环终止,不靠语气解读。Conflictor 的 system
prompt 必须强制末尾单行 `VERDICT: AGREED|REVISE`。

### 循环边界细则

1. **不可用代理**(timeout/crash):重试 1 次;仍失败记 `UNAVAILABLE`,**不**等同 AGREED;循环在
   剩余代理 AGREED 时**暂停**(不交付),入升级队列等用户裁决。
2. **Researcher 异议范围**:阶段 3 只判定"终稿是否忠实引用了我此前的调研"。错引/遗漏/曲解 →
   `REVISE — <具体段落>`;否则 `AGREED`(即使个人不同意最终结论)。Researcher **无权**否决结论本身。
3. **阶段 3 → 1 回退计入 5 轮上限**(往往触发实质改动,conflictor 须重审)。
4. **AGREED 最小有效内容**:必须附至少一行说明;空 AGREED 视为格式违例,等同 REVISE。
5. **同类反复发现**(≥3 轮同一 REVISE 理由):可能是主代理理解偏差(下一版明确复述 conflictor
   立场再修订)/ 真实开放分歧(升级)/ conflictor 提示词过严(升级中标注,允许用户调整后重启,
   轮次清零)。
6. **ROUND_5_ESCALATION 模板**:
   ```
   ROUND_5_ESCALATION:
   - Deliverable: <name + path>
   - Round history (per round, per agent): <verdict log>
   - Open disputes (after 5 rounds): 1. [agent X] 立场 | 主代理立场 | 客观依据 | 起于第几轮
   - Unavailable agents (if any): <list + retry attempts>
   - Recommendation: <accept residual MINOR / accept w/ user override / pause for tool fix / restart>
   - Awaiting user decision.
   ```
7. **严格禁止的作弊**:❌ 主代理悄悄删去 conflictor 反对的章节(必须明文采纳或拒绝并给理由);
   ❌ 修改 conflictor 定义使其更易 AGREED(配置变更须事后记入 ops 改进项);❌ 用第二个 conflictor
   凌驾第一个的 REVISE(一票否决)。

### 各类高风险交付物映射

见 [`team_roster.md`](./team_roster.md) "迭代式对抗循环" 表。

## 五、代理选型协议

非平凡工作分派前,**先读本文档 + team_roster** 找匹配角色 → 找不到再临时任务化 → 高频缺口
**新建专门代理**入下一版。新代理 `.md`(本机 `.claude/agents/<name>.md`)需含:role 描述、触发条件、
工具白名单、I/O 约定、(若适用)与其他代理的协作边界。

## 六、和 sibling 仓库的共享 / 隔离

- **可直接复用**:`codex-*-conflictor`、`codex-pm-planner`、`doc-manager`、`script-maintainer`
  —— 内容近一致,改项目名 + 领域示例(traffic-light 检测 → BEV 检测;Ultralytics → mmdetection3d;
  imgsz/mAP50 → BEV grid/NDS)。conflictor 复用时确认末尾 `VERDICT:` 已强制。
- **承袭 calibration**:`codex-researcher`、`gemini-researcher`、`oss-tool-vetter` 设计语言一致。
- **本项目适配**:`bev-reviewer`(参 `demo-reviewer` 改 ledger schema 与评审 rubric)。
- **钩子**:`graphify_auto_update.py` 可直接复制;`check_bev_coverage.py` 参 `check_demo_coverage.py`
  改 review-target 发现规则(depth-2 `runs/<model>/<run_id>` + `metrics.json`)与 ledger key。

## 七、Round 0 待办

1. 本机安装 4 个 wshobson 插件 + codex 插件;`.claude/settings.local.json` 的 `enabledPlugins` 登记
   (本机操作,不入仓;权限 allow 列表由用户自行添加 —— 自修改权限不应由代理写入)。
2. 自定义代理 `.md` 已落入 `.claude/agents/`:C1-C4、D1-D4、E1-E3(本仓库已创建)。复制/适配时确认
   每个 conflictor 末尾 `VERDICT:` 强制格式;`gemini-researcher` 钉 `gemini-3.1-pro-preview`。
3. 钩子已落入 `.claude/hooks/`:`graphify_auto_update.py`、`check_bev_coverage.py`(均已 py_compile +
   功能自测通过)。`.claude/settings.json` 已 wire 三个钩子。
4. **用 `oss-tool-vetter` 做一次试跑**(子问题:R1 bake-off 选哪些相机-only BEV 检测器)验证
   三方并行 + 整合 + 迭代对抗完整流程,产出进 R1 计划走 C1。
5. **第一个评估 run 之前**确保 `bev-reviewer` + `check_bev_coverage.py` 联动可用 —— 第一份
   metrics.json 就走完"评估 → ledger 写入 → reviewer 评审 → 状态变 current → 报告解锁"完整流程。
6. 验证迭代对抗轮次分布 —— 多数任务期望 1-2 轮收敛;若 >3 轮成常态,检查是 conflictor 提示词太严
   还是主代理草拟质量太低,记入 ops 改进项。
