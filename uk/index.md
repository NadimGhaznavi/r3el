---
title: "Від папки з відео до каталогу з пошуком"
layout: single
lang: uk
locale: uk
language_name: Українська
translation_key: r3el-home
permalink: /uk/
---

Локальна мовна модель допомагає R3el розпізнавати фільми та епізоди серіалів за назвами файлів. R3el знаходить відповідні записи в [The Movie Database](https://www.themoviedb.org/) і додає до каталогу постери, акторський склад та описи епізодів.

[Налаштувати R3el]({{ '/uk/pages/one-batch-identification/' | relative_url }}#run){: .btn}
[Робота з каталогом]({{ '/uk/pages/control-server/' | relative_url }}){: .btn}
[Обробка пакета]({{ '/uk/pages/flowchart/' | relative_url }}){: .btn}

[![Каталог R3el із пошуком і нещодавно доданими фільмами та серіалами]({{ '/pages/images/main-page.uk.svg' | relative_url }})]({{ '/pages/images/main-page.uk.svg' | relative_url }})

## Пакетна обробка

- [Схеми пакетної обробки й окремих файлів]({{ '/uk/pages/flowchart/' | relative_url }}) — обробка пакета та ідентифікація елементів.
- [Імпорт серіалів]({{ '/uk/pages/tv-shows/' | relative_url }}) — визначення серіалів, відповідність епізодів і каталоги призначення.
- [Шаблони каталогів]({{ '/uk/pages/directory-patterns/' | relative_url }}) — фільми з двох частин, окремі фільми з датами та субтитри SRT.
- [Імпорт і очищення джерела]({{ '/uk/pages/import-cleanup/' | relative_url }}) — переміщення, транзакції, конфлікти та очищення.
- [Поведінка під час роботи]({{ '/uk/pages/runtime-behaviour/' | relative_url }}) — запуск, зупинка й завершення пакетів.

## Використання та адміністрування R3el

- [Керування, каталог і журнал подій]({{ '/uk/pages/control-server/' | relative_url }})
- [Сервер ідентифікації та встановлення]({{ '/uk/pages/one-batch-identification/' | relative_url }})
- [Оголошення CMDB і конфігурація]({{ '/uk/pages/configuration/' | relative_url }})
- [Імена файлів і пріоритет форматів]({{ '/uk/pages/file-naming/' | relative_url }})

## Технічна документація

- [Постійна робоча область і стани]({{ '/uk/pages/file-states/' | relative_url }})
- [Схема каталогу]({{ '/uk/pages/schema/' | relative_url }})
- [Повідомлення ZeroMQ]({{ '/uk/pages/zmq-messages/' | relative_url }})
- [Правила розробки]({{ '/uk/pages/coding-guidelines/' | relative_url }})

## Як працює ідентифікація

Локальна модель Qwen працює через [LlamaSrv](https://llamasrv.osoyalce.com/)
([репозиторій GitHub](https://github.com/NadimGhaznavi/llamasrv)) — незалежно
керований сервіс моделі для R3el та інших застосунків. R3el використовує
стандартний порт інференсу LlamaSrv `51001`; панель керування працює на порту
`51000`. Див. [налаштування моделі]({{ '/uk/pages/one-batch-identification/' | relative_url }}).

Сервер обробки запитує дані в LlamaSrv і TMDB, переміщує розпізнані файли та зберігає каталог у MariaDB.

[![Сервер керування передає запити через ZeroMQ і читає записи каталогу з MariaDB.]({{ '/pages/images/batch.uk.svg' | relative_url }})]({{ '/pages/images/batch.uk.svg' | relative_url }})

## Інформація про проєкт

- [README українською]({{ '/uk/pages/readme/' | relative_url }})
- [CHANGELOG (англійською)]({{ '/changelog/' | relative_url }})
- [Інструкції для агентів українською]({{ '/uk/pages/agents/' | relative_url }})

За основу R3el взято [проєкт Ax3l](https://ax3l.osoyalce.com/).

Дані й зображення від [![TMDB]({{ '/pages/images/tmdb.svg' | relative_url }}){: width="100"}](https://www.themoviedb.org/)
