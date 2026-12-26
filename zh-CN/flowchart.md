---
title: "批次与单个条目的流程图"
layout: single
lang: zh-CN
locale: zh-CN
language_name: 简体中文
translation_key: r3el-flowchart
permalink: /zh-CN/pages/flowchart/
---

[返回文档目录]({{ '/zh-CN/' | relative_url }}) · [目录模式]({{ '/zh-CN/pages/directory-patterns/' | relative_url }}) · [导入与清理]({{ '/zh-CN/pages/import-cleanup/' | relative_url }})

## 批次流程

用户选择 **New Batch** 后开始一个批次。R3el 首先处理源目录中的普通文件，然后扫描符合模式的直接子目录。默认目的目录是 `/exports/disk1/archive/media/movies`。

1. 每组最多识别十个普通文件。
2. 如果批次还有空位，逐个处理符合条件的目录。
3. 将结果保留在工作区，供后续检查。

<details markdown="1">
<summary>查看 Mermaid 源码</summary>

```mermaid
flowchart TD
    Start["新批次：源目录、目标目录、批次大小"] --> Select["选择源目录下的普通文件"]
    Select --> Files["每组最多识别并匹配 10 个普通文件"]
    Files --> Capacity{"批次还有剩余容量吗？"}
    Capacity -->|是| Scan["扫描直接子目录中支持的模式"]
    Capacity -->|否| Finish["完成批次；结果保留在工作区"]
    Scan --> DirectoryItems["逐个处理目录条目"]
    DirectoryItems --> Finish
```

</details>

**批次大小计算的是选中项数，而不是显示的行数。** 普通文件占一个名额；符合条件的目录也占一个名额，即使其中包含多部电影。不匹配的目录保持原样。嵌套目录会被父目录的扫描包含，但不会单独排队。

## 单个条目流程

普通文件和匹配的目录条目都通过下列识别与匹配流程。每种结果最终返回批次，继续处理下一项。

| TMDB 搜索结果 | R3el 的处理方式 |
| --- | --- |
| 一个匹配项 | 导入视频和配对字幕，再保存媒体目录记录。 |
| 多个匹配项 | 让模型选择候选项。如果选择无效，留待人工检查。 |
| 没有匹配项 | 重试识别并搜索相邻年份。仍未解决的文件留待人工检查。 |

<details markdown="1">
<summary>查看 Mermaid 源码</summary>

```mermaid
flowchart TD
    Identify["LLM 提供片名、年份和置信度"] --> Accepted{"识别结果有效吗？"}
    Accepted -->|否，尝试用尽| Review["标记未解决，等待人工检查"]
    Accepted -->|是| TMDB["按片名和年份搜索 TMDB"]
    TMDB --> Count{"匹配结果数量？"}
    Count -->|一个| Import["导入媒体和关联的 SRT；保存目录；清理源文件"]
    Count -->|多个| Choose["LLM 选择编号候选项"]
    Choose --> Confident{"选择有效吗？"}
    Confident -->|是| Import
    Confident -->|否| Review
    Count -->|零个| Retry["重新识别和搜索，随后搜索相邻年份"]
    Retry --> Found{"找到匹配吗？"}
    Found -->|一个| Import
    Found -->|多个| Choose
    Found -->|没有| Review
    Import --> Next["继续处理下一项"]
    Review --> Next
```

</details>

为了简洁，流程图合并了重试步骤：识别有两次纠正机会；TMDB 零结果时最多重新识别三次，再按最终年份的前一年和后一年搜索。单项未解决不会阻止批次结束，但意外处理错误可能停止批次。

目录中没有年份的电影使用专门的[缺失年份流程]({{ '/zh-CN/pages/directory-patterns/' | relative_url }})：模型通过完整文件列表推断年份或选择 No year，再查询 TMDB 并在必要时选择候选结果。无年份搜索始终返回 LLM 作选择，不进入普通零结果重试流程。

**Stop Batch** 在当前操作完成后停止。**Clear Current Batch** 如有需要先请求停止，等待工作进程释放工作区，再清除工作记录；正式媒体目录、已导入文件和 Event Log 历史不受影响。**Current Task** 显示最近一条批次事件。

另见[目录模式]({{ '/zh-CN/pages/directory-patterns/' | relative_url }})、[导入及清理]({{ '/zh-CN/pages/import-cleanup/' | relative_url }})和[持久化工作区]({{ '/zh-CN/pages/file-states/' | relative_url }})。
