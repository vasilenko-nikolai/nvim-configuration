# Neovim configuration

Конфигурация Neovim для Python и Go: LSP, автодополнение, сниппеты,
поиск Telescope, дерево файлов Neo-tree, Git-индикация и тема Gruvbox.
Инструкция рассчитана на Linux (включая WSL); пути Python-окружений в коде
используют `bin/python`, поэтому Windows без WSL требует адаптации.

## Зависимости на новой машине

Все команды должны быть доступны в `PATH` того терминала, из которого запускается Neovim.

| Зависимость | Для чего нужна |
| --- | --- |
| **Neovim 0.12+**, сборка с LuaJIT | Используемые LSP API и ветка `main` nvim-treesitter; локально проверяется на 0.12.6 |
| **Git >= 2.19** | Загрузка lazy.nvim, плагинов и Git-функции |
| **curl, tar, gzip, unzip**, CA-сертификаты | Загрузка и распаковка плагинов, парсеров и инструментов Mason |
| **C-компилятор** (`cc`/GCC/Clang), `make` | Сборка Tree-sitter-парсеров; в Debian/Ubuntu пакет `build-essential` |
| **tree-sitter-cli >= 0.26.1** (`tree-sitter`) | Установка и обновление парсеров; ставить через системный менеджер пакетов, Cargo или официальный бинарник, не npm |
| **Node.js поддерживаемой LTS-версии и npm** | Установка и запуск Pyright |
| **Python 3**, модуль **venv**, **pip** | Python-проекты и виртуальные окружения |
| **Go актуальной стабильной версии** | Go-проекты и установка gopls; версия должна удовлетворять требованиям устанавливаемого gopls |
| **ripgrep** (`rg`) | Поиск текста в Telescope |
| **fd** (`fd` или `fdfind`) | Поиск файлов и Python-окружений |
| **wl-clipboard** для Wayland **или xclip** для X11 | Системный буфер обмена (`clipboard=unnamedplus`) |
| Терминал с поддержкой цветов | Отображение интерфейса; Nerd Font рекомендуется для иконок Neo-tree |

Для установки нужен сетевой доступ к GitHub, npm, реестру/релизам Mason,
источникам парсеров и Go-модулям. Для SSH-клонирования нужен OpenSSH-клиент
и SSH-ключ, добавленный в GitHub; для HTTPS-клонирования публичного репозитория ключ не нужен.

Пример установки базовых пакетов Debian/Ubuntu:

```bash
sudo apt update
sudo apt install -y git curl ca-certificates tar gzip unzip build-essential \
  python3 python3-venv python3-pip ripgrep fd-find openssh-client
# Выберите пакет под свою графическую сессию:
sudo apt install -y wl-clipboard  # Wayland
# sudo apt install -y xclip      # X11
```

Отдельно установите Neovim 0.12+, Node.js LTS с npm, Go и tree-sitter-cli
нужных версий: пакеты дистрибутива могут быть старее требований.
Официальные инструкции: [Neovim](https://github.com/neovim/neovim/blob/master/INSTALL.md),
[Node.js](https://nodejs.org/en/download), [Go](https://go.dev/doc/install),
[Tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/tree/master/crates/cli).
Если выбран Cargo, сначала нужен Rust/Cargo, затем `cargo install --locked tree-sitter-cli`;
добавьте `~/.cargo/bin` в `PATH`. Rust не требуется при установке готового бинарника.

Проверка перед первым запуском:

```bash
nvim --version       # >= 0.12
tree-sitter --version # >= 0.26.1
git --version
node --version
npm --version
go version
python3 --version
cc --version
rg --version
fd --version || fdfind --version
```

В Debian/Ubuntu допустимо имя `fdfind`: плагины умеют его обнаруживать.
Для WSL или удалённого SSH-сеанса отдельно настройте доступный Neovim
clipboard-провайдер (`:help clipboard`); установка xclip сама по себе
не даёт доступа к буферу локального компьютера без графической сессии.

## Установка конфигурации

Если каталог конфигурации уже существует, сначала сохраните его:

```bash
config_root="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$config_root"
if [ -e "$config_root/nvim" ]; then
  mv "$config_root/nvim" "$config_root/nvim.backup.$(date +%Y%m%d-%H%M%S)"
fi
git clone https://github.com/vasilenko-nikolai/nvim-configuration.git "$config_root/nvim"
nvim
```

SSH-вариант адреса: `git@github.com:vasilenko-nikolai/nvim-configuration.git`.
Для стандартного пути запускайте без переопределённого `NVIM_APPNAME`.

1. На первом запуске lazy.nvim загрузится автоматически и установит плагины.
2. Выполните `:Lazy restore`, чтобы привести плагины к версиям из `lazy-lock.json`,
   дождитесь завершения и перезапустите редактор.
3. Откройте `:Mason` и дождитесь установки `pyright`, `ruff`, `gopls`.
   Они указаны в `ensure_installed` и включаются автоматически. Если установка
   не удалась, после исправления зависимостей выполните `:MasonInstall pyright ruff gopls`.
4. Tree-sitter автоматически устанавливает парсеры Python, Go, gomod, gowork,
   gosum, Lua, Bash, Markdown, Markdown inline, JSON, TOML и YAML.
   Дождитесь завершения; установка асинхронная. После обновления плагина используйте `:TSUpdate`.
5. Перезапустите Neovim и откройте файл внутри Python- или Go-проекта.

Плагины хранятся в `stdpath('data')/lazy`, инструменты Mason — в
`stdpath('data')/mason`. На обычном Linux это `~/.local/share/nvim`.
Не нужно копировать эти каталоги с другой машины: бинарники и парсеры
должны устанавливаться под её ОС и архитектуру.

`lazy-lock.json` фиксирует версии плагинов, но не версии серверов Mason,
системных программ или зависимостей ваших проектов.
Требования Tree-sitter можно сверить с [README закреплённой версии](https://github.com/nvim-treesitter/nvim-treesitter/blob/52773f0d13a0c11d0c3ef33c14ab6ecc1c17148b/README.md),
системные требования Mason — с [документацией Mason](https://github.com/mason-org/mason.nvim#requirements).

## Что устанавливается автоматически

- lazy.nvim — менеджер плагинов.
- nvim-lspconfig, mason.nvim, mason-lspconfig.nvim — настройка и установка LSP.
- Pyright — типы и навигация Python; Ruff — диагностика, форматирование и импорты Python;
  gopls — Go, включая форматирование с `gofumpt = true`.
- nvim-cmp, cmp-nvim-lsp, cmp-buffer, cmp-path, cmp_luasnip и LuaSnip —
  автодополнение и локальные сниппеты из `snippets/`.
- nvim-treesitter — парсеры и подсветка.
- telescope.nvim, plenary.nvim — поиск; venv-selector.nvim — выбор Python-окружения.
- neo-tree.nvim, nui.nvim, nvim-web-devicons — дерево файлов и иконки.
- gitsigns.nvim, nvim-autopairs, gruvbox.nvim — Git-индикация, парные символы и тема.

Отдельные `black`, `isort`, `goimports`, `gofumpt`, `pynvim`, npm-пакет `neovim`,
DAP, debugpy и ToggleTerm для этой конфигурации не требуются.
`uv`, `tmux` и `pytest` — дополнительные инструменты рабочего процесса,
а не обязательные зависимости редактора.

## Подготовка проектов

Python (в корне проекта):

```bash
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt  # если проект использует этот файл
# python -m pip install pytest            # если тесты проекта используют pytest
nvim .
```

Вместо стандартного venv можно использовать отдельно установленный `uv`:
`uv venv .venv`. Pyright выбирает активный `VIRTUAL_ENV`, затем `.venv`/`venv`
в корне проекта. Выбор другого окружения — `<Space>sv` в Python-буфере.
Mason не устанавливает библиотеки проекта; используйте его собственную инструкцию.

В существующем Go-проекте с `go.mod` выполните `go mod download`, затем `nvim .`.
Для нового проекта сначала создайте модуль: `go mod init <module-path>`.
Запуск и тесты выполняются в терминале, например `python -m pytest` и `go test ./...`.

## Сохранение и форматирование

AutoSave включён: сохраняет изменения через 800 мс после выхода из insert mode
или правки в normal mode. Безымянные, служебные, readonly и немодифицируемые буферы
пропускаются. `:AutoSaveToggle` переключает автосохранение;
`:lua vim.b.autosave = false` отключает его для текущего буфера.

При `:w` и AutoSave конфигурация **не запускает форматирование и организацию импортов**.
Используйте `<Space>cf` и `<Space>ci` вручную при подключённом LSP.
Организация импортов может удалять неиспользуемые импорты.
Настройка `vim.b.autoformat` здесь не используется.

Обычные операции копирования/вставки используют системный буфер обмена.
Telescope исключает `.git`, `__pycache__` и `.pyc`; `.venv`/`venv` дополнительно
исключаются только из поиска файлов и текста, чтобы не мешать VenvSelect.

## Основные сочетания клавиш

Leader — пробел.

| Клавиши | Действие |
| --- | --- |
| `jk` в insert mode | Выход в normal mode |
| `<Space>e` / `<Space>o` | Открыть / закрыть Neo-tree |
| `<Space>ff` / `<Space>fw` | Поиск файлов / текста |
| `<Space>fb` / `<Space>fh` | Буферы / справка |
| `<Space>gb` / `<Space>gc` / `<Space>gs` | Git-ветки / коммиты / статус |
| `<Space>ls` | Символы документа |
| `gd` / `gr` / `gi` | Определения / ссылки / реализации |
| `<Space>r` / `<Space>ca` | Переименование / code actions |
| `<Space>cf` / `<Space>ci` | Форматирование / организация импортов |
| `<Space>se` | Диагностика под курсором |
| `<Space>sv` | Выбор Python-окружения |
| `<Space>bn` / `<Space>bp` / `<Space>bd` / `<Space>bt` | Следующий / предыдущий / удалить / альтернативный буфер |
| `Ctrl-Space` / `Ctrl-e` | Открыть / закрыть меню автодополнения |
| `Tab` / `Shift-Tab`, `Enter` | Выбор пункта автодополнения, подтверждение выбранного |
| `Ctrl-j` / `Ctrl-k` | Следующее / предыдущее поле сниппета |

Python-сниппеты: `fn`, `afn`, `ffn`, `affn`, `main`.

## Проверка и устранение проблем

В Neovim выполните:

```vim
:checkhealth lazy
:checkhealth mason
:checkhealth nvim-treesitter
:checkhealth vim.lsp
:checkhealth vim.provider
:Mason
```

- Ошибка установки LSP: откройте `:MasonLog`, проверьте Node/npm, Go, сеть и распаковщики.
- Нет Python-импортов: установите зависимости проекта и выберите окружение через `<Space>sv`.
- Нет подсветки: проверьте `tree-sitter --version`, C-компилятор и выполните `:TSUpdate`.
- Не работает поиск текста: проверьте `rg`; поиск окружений — `fd`/`fdfind`.
- Не работает системный буфер: проверьте clipboard-провайдер и доступ к Wayland/X11.
- Иконки отображаются квадратами: установите Nerd Font и выберите его в настройках терминала.
