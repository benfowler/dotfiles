# neovim

Minimal Neovim configuration managed with [lazy.nvim](https://github.com/folke/lazy.nvim).

## Setup

`~/.config/nvim` is **not** a single symlink — individual subdirectories and
files are symlinked into this repo. `lazy-lock.json` is also symlinked:

```sh
ln -s ~/Repos/github.com/benfowler/dotfiles/neovim/lazy-lock.json ~/.config/nvim/lazy-lock.json
```

## Development tooling

This project uses [task](https://task.jdx.dev/) to manage tool versions and tasks.

```sh
# make sure mandatory tools are installed
brew install go-task luacheck stylua
```

### Tasks

| Task | Description |
|------|-------------|
| `task run fmt` | Format all Lua files with StyLua |
| `task run fmt-check` | Check formatting without modifying files |
| `task run lint` | Lint Lua files with luacheck |
| `task run smoke` | Headless Neovim startup smoke test |
| `task test` | Meeting summary formatter regression tests (no plugins) |

## Meeting summaries

Select a pasted Teams/Copilot summary in a Markdown buffer and run
`:FileMeetingAiSummary` to file it under the nearest `meetings/` directory.
Meeting notes and follow-up tasks use four spaces per bullet nesting level,
as required by Zensical, whether the input uses two or four spaces.
Follow-up tasks are grouped by the top-level task's owner; nested children
stay with their parent and retain any owner text of their own.

## Plugin lockfile

`lazy-lock.json` records the exact commit SHA of every installed plugin.
It is committed to this repo so all machines run identical plugin versions.

### Workflow

**Deliberate update:**
```sh
# Inside Neovim:
:Lazy update

# Then in the shell:
git diff neovim/lazy-lock.json   # review what changed
git add neovim/lazy-lock.json
git commit -m "neovim: bump plugins"
```

**Roll back a broken update:**
```sh
git checkout HEAD~1 -- neovim/lazy-lock.json

# Inside Neovim:
:Lazy restore
```
