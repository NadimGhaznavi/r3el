---
title: "Turn a folder of videos into a searchable library"
layout: single
lang: en
locale: en-US
language_name: English
translation_key: r3el-home
permalink: /
---

R3el uses a local language model to identify movies and TV episodes from filenames. It matches them with [The Movie Database](https://www.themoviedb.org/) to bring posters, cast lists and episode details into your catalogue.

[Set up R3el]({{ '/pages/one-batch-identification.html' | relative_url }}#run){: .btn}
[Catalogue guide]({{ '/pages/control-server.html' | relative_url }}){: .btn}
[Follow a batch]({{ '/pages/flowchart.html' | relative_url }}){: .btn}

[![R3el catalogue with poster artwork, title search and category filters]({{ '/pages/images/main-page.png' | relative_url }})]({{ '/pages/images/main-page.png' | relative_url }})

## Batch processing

- [Batch and per-item flowcharts]({{ '/pages/flowchart.html' | relative_url }}) — batch processing and individual item identification.
- [TV show imports]({{ '/pages/tv-shows.html' | relative_url }}) — series detection, episode mappings, and automatic TV destinations.
- [Directory patterns]({{ '/pages/directory-patterns.html' | relative_url }}) — two-part movies, separate dated movies, and SRT associations.
- [Import and source cleanup]({{ '/pages/import-cleanup.html' | relative_url }}) — moves, commits, conflicts, and cleanup.
- [Runtime behaviour]({{ '/pages/runtime-behaviour.html' | relative_url }}) — starting, stopping, and completing batches.

## Using and operating R3el

- [Control, Catalogue, and Event Log]({{ '/pages/control-server.html' | relative_url }})
- [Identification server and installation]({{ '/pages/one-batch-identification.html' | relative_url }})
- [CMDB declarations and runtime configuration]({{ '/pages/configuration.html' | relative_url }})
- [File naming and format preference]({{ '/pages/file-naming.html' | relative_url }})

## Technical reference

- [Persistent workspace and states]({{ '/pages/file-states.html' | relative_url }})
- [Catalogue schema]({{ '/pages/schema.html' | relative_url }})
- [ZeroMQ messages]({{ '/pages/zmq-messages.html' | relative_url }})
- [Coding guidelines]({{ '/pages/coding-guidelines.html' | relative_url }})

## How identification works

The local Qwen model runs through [LlamaSrv](https://llamasrv.osoyalce.com/)
([GitHub repository](https://github.com/NadimGhaznavi/llamasrv)), an independently
managed model service shared by R3el and other applications. R3el uses LlamaSrv's
default inference port `51001`. Its control panel uses port `51000`. See
[model setup]({{ '/pages/one-batch-identification.html' | relative_url }}#llamasrv-model-service).

The batch server queries LlamaSrv and TMDB, moves matched files and saves the catalogue in MariaDB.

[![Control sends batch requests over ZeroMQ and reads saved catalogue entries from MariaDB.]({{ '/pages/images/batch.en.svg' | relative_url }})]({{ '/pages/images/batch.en.svg' | relative_url }})

## Project information

- [README](https://github.com/NadimGhaznavi/r3el#readme)
- [Changelog]({{ '/changelog/' | relative_url }})
- [Repository agent instructions](https://github.com/NadimGhaznavi/r3el/blob/main/AGENTS.md)

R3el grew out of the [Ax3l project](https://ax3l.osoyalce.com/).

Data and artwork by [![TMDB]({{ '/pages/images/tmdb.svg' | relative_url }}){: width="100"}](https://www.themoviedb.org/)
