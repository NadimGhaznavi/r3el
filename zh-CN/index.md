---
title: "把视频文件夹变成可搜索的媒体库"
layout: single
lang: zh-CN
locale: zh-CN
language_name: 简体中文
translation_key: r3el-home
permalink: /zh-CN/
---

R3el 使用本地语言模型，根据文件名识别电影和电视剧集，再从 [The Movie Database](https://www.themoviedb.org/) 匹配相应的条目，将海报、演员名单和单集介绍保存到媒体目录中。

[设置 R3el]({{ '/zh-CN/pages/one-batch-identification/' | relative_url }}#run){: .btn}
[媒体目录指南]({{ '/zh-CN/pages/control-server/' | relative_url }}){: .btn}
[了解批处理]({{ '/zh-CN/pages/flowchart/' | relative_url }}){: .btn}

[![R3el 媒体目录中的搜索选项和最近添加的影视条目]({{ '/pages/images/main-page.zh-CN.svg' | relative_url }})]({{ '/pages/images/main-page.zh-CN.svg' | relative_url }})

## 批量处理

- [批次和单个条目的流程图]({{ '/zh-CN/pages/flowchart/' | relative_url }})：批量处理及单个文件识别。
- [电视剧导入]({{ '/zh-CN/pages/tv-shows/' | relative_url }})：识别剧集、映射单集并自动确定目的目录。
- [目录模式]({{ '/zh-CN/pages/directory-patterns/' | relative_url }})：分为两部分的电影、不同年份的电影及 SRT 字幕关联。
- [导入与源文件清理]({{ '/zh-CN/pages/import-cleanup/' | relative_url }})：文件移动、事务、冲突和清理。
- [运行时行为]({{ '/zh-CN/pages/runtime-behaviour/' | relative_url }})：启动、停止与完成批次。

## 使用与运行 R3el

- [控制台、媒体目录与事件日志]({{ '/zh-CN/pages/control-server/' | relative_url }})
- [识别服务器和安装]({{ '/zh-CN/pages/one-batch-identification/' | relative_url }})
- [CMDB 声明和运行时配置]({{ '/zh-CN/pages/configuration/' | relative_url }})
- [文件命名及格式优先级]({{ '/zh-CN/pages/file-naming/' | relative_url }})

## 技术参考

- [持久化工作区和状态]({{ '/zh-CN/pages/file-states/' | relative_url }})
- [媒体目录数据库结构]({{ '/zh-CN/pages/schema/' | relative_url }})
- [ZeroMQ 消息]({{ '/zh-CN/pages/zmq-messages/' | relative_url }})
- [编码规范]({{ '/zh-CN/pages/coding-guidelines/' | relative_url }})

## 影片识别原理

本地 Qwen 模型由 [LlamaSrv](https://llamasrv.osoyalce.com/)
（[GitHub 仓库](https://github.com/NadimGhaznavi/llamasrv)）运行。
该模型服务独立管理，供 R3el 和其他应用使用。R3el 使用 LlamaSrv 的默认推理端口
`51001`；控制面板使用端口 `51000`。参见[模型设置]({{ '/zh-CN/pages/one-batch-identification/' | relative_url }})。

批处理服务器向 LlamaSrv 和 TMDB 发送请求，移动已匹配的文件，并将目录记录保存到 MariaDB。

[![控制服务器通过 ZeroMQ 发送批处理请求，并从 MariaDB 读取已保存的目录记录。]({{ '/pages/images/batch.zh-CN.svg' | relative_url }})]({{ '/pages/images/batch.zh-CN.svg' | relative_url }})

## 项目信息

- [README 中文版]({{ '/zh-CN/pages/readme/' | relative_url }})
- [CHANGELOG（英文）]({{ '/changelog/' | relative_url }})
- [代理开发说明中文版]({{ '/zh-CN/pages/agents/' | relative_url }})

R3el 的架构和代码源于 [Ax3l 项目](https://ax3l.osoyalce.com/)。

数据与图片来源 [![TMDB]({{ '/pages/images/tmdb.svg' | relative_url }}){: width="100"}](https://www.themoviedb.org/)
