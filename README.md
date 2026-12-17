# quantviews

Личный аналитический сайт Марселя Салихова: экономика, данные, финансы и
аналитические системы. Собран на [Quarto](https://quarto.org), публикуется на
GitHub Pages.

Сайт: <https://quantviews.github.io/>

## Разделы

| Раздел | Источник | Как устроен |
|---|---|---|
| Блог | `posts/` | Quarto listing, RSS в `posts.xml` |
| Исследования | `research.qmd`, `notes/research/*.qmd` | Заметки и избранная библиография |
| Проекты | `projects.qmd`, `projects/` | Карточки + сводная таблица |
| Преподавание | `courses.qmd`, `courses/` | Курсы и учебные материалы |
| Выступления | `talks/` | Quarto listing (grid) |
| Комментарии в СМИ | `media/` | Quarto listing |
| Технические заметки | `notes/` | Заметки по инструментам |
| Об авторе | `about.qmd` | - |

## Рассылка quantviews

Полный текст выпуска хранится в `notes/newsletter/*.qmd`. Скопируйте структуру
первого выпуска, задайте уникальное имя, номер, дату, описание и категорию
«Рассылка». Вторая категория задаёт тему Publishing. Для графика используйте
PNG или JPEG с описанием. До публикации можно указать `draft: true`.
После полной сборки Quarto выпуск доступен в архиве `newsletter.html`
и ленте `newsletter.xml`. Publishing импортирует веб-версию из notes.

Для экспорта письма после сборки нужны Python и beautifulsoup4.

```sh
python scripts/newsletter.py 001-vietnam ../quantviews-001.html
```

Файл предназначен для HTML-редактора Unisender. Сначала проверьте публичные
ссылки и картинку, затем пробное письмо. Экспорт и публикация на сайте ничего
не отправляют. Отправка и учёт почтового выпуска отдельно от веб-версии.
База контактов остаётся в почтовом сервисе. Публичный блок подписки находится
в `_subscribe.qmd`. При подключении формы обновите `privacy.qmd`.

## Исследования и Publishing

Новая заметка в `notes/research/` получает постоянный адрес по имени файла.
Нужны title, date (ГГГГ-ММ-ДД), description и categories.
Первым тегом укажите «Исследование», второй совпадает с рубрикой Publishing.
Для избранного укажите `featured: true`, image и image-alt.
Такие материалы выходят на главной отдельно от общей ленты.
Снятие признака возвращает материал в хронологическую ленту.

Publishing читает метаданные опубликованных файлов из main по расписанию.
Раздел сайта формируется из тех же заметок. Ссылки на журнальные статьи
в библиографии сами по себе не создают новых записей в архиве.
После полной сборки локальный тест с PyYAML проверяет импорт и повторы
в одноразовой базе без обращения к рабочему порталу.

```sh
python -B scripts/check_publishing.py PATH_TO_CONTROL_CENTER
```

## Оформление

- `_brand.yml` - палитра, шрифты, логотип (Quarto brand).
- `styles.scss` - правила, компилируемые вместе с темой (основное место для стилей).
- `styles.css` - правила, подключаемые после темы; используется для точечных
  переопределений, которых нельзя добиться в `styles.scss`.

Темы: `cosmo` (светлая) и `darkly` (тёмная).

## Локальная разработка

```bash
quarto preview     # живой предпросмотр
quarto render      # сборка в _site/
```

Выполнение кода в документах отключено (`execute: enabled: false`) - `.qmd`
рендерятся как разметка.

## Новый пост

```
posts/YYYY-MM-DD-latinskiy-slug/
  index.qmd
  images/            # изображения поста лежат рядом с ним
```

Обязательные поля frontmatter: `title`, `date`, `author`, `categories`,
`description`. Слаги - латиницей: посты, перенесённые с Blogspot, сохраняют
старые кириллические адреса через `aliases:`, поэтому такие поля трогать не нужно.

## Публикация

- `.github/workflows/publish.yml` - рендер и деплой в ветку `gh-pages` при push в `main`.
- `.github/workflows/telegram.yml` - анонс нового поста в [@quantviews](https://t.me/quantviews).
  Требует секрет `TELEGRAM_BOT_TOKEN`; ручной запуск отправляет тестовое сообщение.

## Служебные скрипты

Разовые инструменты миграции с Blogspot, в обычной работе не нужны:

| Скрипт | Назначение |
|---|---|
| `scripts/migrate_blogspot.py` | выгрузка постов из Blogspot в `.qmd` |
| `scripts/fix_yaml.py`, `scripts/fix_migrated_posts.py` | правка frontmatter после выгрузки |
| `scripts/fix_descriptions.py` | перегенерация полей `description` |
| `scripts/transliterate_slugs.py` | латинские слаги + `aliases` на старые адреса |
| `scripts/tidy_frontmatter.py` | нормализация `title` / `description` / `aliases` |
| `scripts/retry_wayback.py` | повторная попытка вытащить недоступные картинки из Wayback Machine |
