---
name: how
description: "用于「X 如何运作」（how does X work）、修改前的代码讲解，以及放置位置、归属或分层问题，如「这应该放哪」（where should this live）、「这归哪个包管理」（which package owns this）、「这一层合适吗」（is this the right layer）。解释子系统架构、运行流程，并帮助新接手者建立理解框架。要了解设计动机请用 why。"
disable-model-invocation: true
---

# How

探索代码库，回答「X 是如何运作的？」这类问题。

如果范围有歧义，先说明自己的理解，再开始探索。用户可以随时纠正方向。

## 1. 讲解

启动一个 Task 子代理，设置 `subagent_type: generalPurpose` 和 `readonly: true`，让它一次完成探索与讲解。把用户的问题和以下任务说明交给它：

> 你正在为一名资深工程师撰写架构说明。请探索代码库，写出一份说明，让不熟悉这个领域的资深工程师读完后能在脑中清晰地勾勒出系统的运作方式。他们对架构的理解应足以让他们有把握地开始在其中工作。你对代码库只有只读访问权限。

## 2. 呈现

呈现子代理的输出。可以为提高可读性或补充对话背景做轻微编辑，不要大幅改写。
