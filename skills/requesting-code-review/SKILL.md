---
name: requesting-code-review
description: 在完成任务、实现主要功能或合并之前使用，验证工作成果是否满足需求
---

# 请求代码审查

派发代码审查子代理，在问题扩散之前发现它们。审查员获得精确构建的评估上下文——而不是你会话的历史记录。这使审查员专注于工作产出而非你的思考过程，同时为你保留继续工作的上下文。

**核心原则：** 审查一次跑透，finding 一次修完——不靠反复重审收敛。

## 何时请求审查

**必须：**
- 在 subagent-driven-development 中**所有任务完成后、与 spec-review 同轮派发**（整体审查门控的质量侧）。**不以 spec-review 通过为前提**——判据是交付物含可执行代码
- 在完成主要功能后
- 在合并到 main 之前

**可选但有价值：**
- 卡住时（新的视角）
- 重构之前（基线检查）
- 修复复杂 bug 之后

## 如何请求

**1. 获取 git SHA：**
```bash
BASE_SHA=$(git merge-base origin/main HEAD)
HEAD_SHA=$(git rev-parse HEAD)
```

**2. 派发代码审查子代理：**

使用 Task 工具，类型为 `general-purpose`，填写 `code-reviewer.md` 中的模板

**占位符：**
- `{DESCRIPTION}` — 你构建内容的简要摘要
- `{PLAN_OR_REQUIREMENTS}` — 应该实现什么
- `{BASE_SHA}` — 起始 commit
- `{HEAD_SHA}` — 结束 commit

**3. 根据反馈行动：**
- **ONE fix**：全部 finding（含 spec-review 侧）打包给同一个新实现者，一次修完——逐条单独派 = N 倍启动成本，同文件 finding 还互相覆盖
- 修完**逐条核对处置**（已修 / 判不成立 / 延后），不重跑审查
- 次要问题先按「用户实际拿到什么」重判：够格的升进修复，其余显式延后并告知用户
- 如果审查员错了，据理反驳（附理由）；推翻已采纳裁决的写进「结论冲突」交用户，不自动改反

## 示例

```
[刚完成 Task 2：添加验证函数]

你：让我在继续之前请求代码审查。

BASE_SHA=$(git log --oneline | grep "Task 1" | head -1 | cut -d' ' -f1)
HEAD_SHA=$(git rev-parse HEAD)

[派发代码审查子代理]
  DESCRIPTION: 添加了 verifyIndex() 和 repairIndex()，包含 4 种问题类型
  PLAN_OR_REQUIREMENTS: deployment-plan.md 中的 Task 2
  BASE_SHA: a7981ec
  HEAD_SHA: 3df7661

[子代理返回]:
  优点：架构整洁，真实测试
  问题：
    重要：缺少进度指示器
    次要：魔法数字 (100) 用于报告间隔
  评估：可以继续

你：[修复进度指示器]
[继续 Task 3]
```

## 与工作流的集成

**子代理驱动开发：**
- 所有任务完成、与 spec-review **同轮**派发（**整体 code-review**）
- 看到全量 diff，具备全局视角
- ONE fix 后逐条核对处置，核对通过再进入 finishing-a-development-branch

**临时开发：**
- 合并前审查
- 卡住时审查

## 常见合理化

| 借口 | 现实 |
|------|------|
| "我自己看 diff 就行，不用派审查员" | 两条理由：**独立视角**——fresh 上下文对照 spec 强于作者自审；**上下文经济**——diff 与评估留在它的上下文里，**只有 finding 回到你这里**（协调者尤其如此：inline 审全量 diff 会烧掉你驱动工作所需的窗口）。 |
| "审查员需要我的整段会话历史才能理解改动" | 给它精确构建的上下文，不要给会话历史。这样它盯的是工作产出，不是你的思考过程。 |
| "这个太简单，不值得审" | 简单改动也会咬人；一次审查的成本远低于一次扩散。 |

## 红线

**绝对禁止：**
- 因为"很简单"而跳过审查
- 忽略严重问题
- 带着未修复的重要问题继续
- 与有效的技术反馈争论

**如果审查员错了：**
- 用技术理由反驳
- 展示证明其正常工作的代码/测试
- 请求澄清

参见模板：[code-reviewer.md](./code-reviewer.md)
