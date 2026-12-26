---
title: Batch and per-item flowcharts
layout: single
lang: en
locale: en-US
language_name: English
translation_key: r3el-flowchart
---

[Documentation index]({{ '/' | relative_url }}) · [Directory patterns]({{ '/pages/directory-patterns.html' | relative_url }}) · [Import and cleanup]({{ '/pages/import-cleanup.html' | relative_url }})

## Batch flow

A batch starts when the user chooses **New Batch**. R3el handles files directly
inside the source first, then scans immediate child directories for supported
patterns. The destination defaults to `/exports/disk1/archive/media/movies`.

1. Identify ordinary files in groups of up to ten.
2. If the batch has room, process matching directories one at a time.
3. Keep the results in the workspace for review.

<details markdown="1">
<summary>View Mermaid source</summary>

```mermaid
flowchart TD
    Start["New Batch: source, destination, batch size"] --> Select["Select ordinary files directly inside the source"]
    Select --> Files["Identify and match ordinary files in groups of up to 10"]
    Files --> Capacity{"Batch capacity remains?"}
    Capacity -->|Yes| Scan["Scan immediate child directories for supported patterns"]
    Capacity -->|No| Finish["Finish batch; keep results in workspace"]
    Scan --> DirectoryItems["Process matched directory items one at a time"]
    DirectoryItems --> Finish
```

</details>

**Batch size counts selections, not displayed rows.** An ordinary file counts
as one; a matched directory also counts as one, even when it yields several
movies. Unmatched directories are left untouched. Nested directories contribute
to their parent's scan, but are not separately queued.

## Per-item flow

Ordinary files and matched directory items use the identification and matching
flow below. Each outcome returns to the batch to continue with the next item.

| TMDB result | What R3el does |
| --- | --- |
| One match | Import the video and paired subtitles, then save the catalogue entry. |
| Several matches | Ask the model to choose a candidate. Leave an invalid choice for review. |
| No match | Retry identification and search nearby years. Leave unresolved files for review. |

<details markdown="1">
<summary>View Mermaid source</summary>

```mermaid
flowchart TD
    Identify["LLM supplies title, year, confidence"] --> Accepted{"Valid identification?"}
    Accepted -->|No, attempts exhausted| Review["Leave unresolved for review"]
    Accepted -->|Yes| TMDB["Search TMDB by title and year"]
    TMDB --> Count{"Number of matches?"}
    Count -->|One| Import["Import media and associated SRTs; save catalogue; clean up"]
    Count -->|Multiple| Choose["LLM chooses a numbered candidate"]
    Choose --> Confident{"Valid selection?"}
    Confident -->|Yes| Import
    Confident -->|No| Review
    Count -->|Zero| Retry["Retry identification and search; then adjacent years"]
    Retry --> Found{"A match found?"}
    Found -->|One| Import
    Found -->|Multiple| Choose
    Found -->|No| Review
    Import --> Next["Continue with the next item"]
    Review --> Next
```

</details>

The per-item flow groups retries for readability: identification allows two corrective
retries; zero TMDB results allow three fresh identifications before searches at
the final year minus one and plus one. Individual unresolved results do not
prevent the batch finishing. Unexpected processing errors can stop it.

Directory movies without filename years use the focused
[missing-year flow]({{ '/pages/directory-patterns.html' | relative_url }}): infer a year or choose No year from
the full listing, query TMDB, then select from the results when needed. No-year
searches always return to the LLM for selection; this route does not use the
ordinary zero-result retry loop above.

**Stop Batch** finishes the current operation before stopping. **Clear Current
Batch** requests a stop if necessary, waits for the worker to release the
workspace, then clears working records. Catalogue entries, imported files, and
Event Log history remain. **Current Task:** shows the latest batch event.

See [Directory patterns]({{ '/pages/directory-patterns.html' | relative_url }}) for discovery decisions,
[Import and cleanup]({{ '/pages/import-cleanup.html' | relative_url }}) for filesystem operations, and
[Persistent workspace]({{ '/pages/file-states.html' | relative_url }}) for saved states.
