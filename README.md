# kguzek/dotfiles

Welcome to my personal terminal configuration!

## Overview

This repository contains a basic configuration of vim, a more advanced configuration of neovim based on [NvChad](https://github.com/nvchad/starter), and Zsh dotfiles specific to my use cases as a web developer. Language toolchains (Node.js, pnpm, Erlang/Elixir, global npm CLIs) are managed by [mise](https://mise.jdx.dev), configured in [`.config/mise/config.toml`](./.config/mise/config.toml).

## Installation

1. Clone the repo into a folder of your choice and `cd` into it
2. Install Git, curl and [Zsh](https://github.com/ohmyzsh/ohmyzsh/wiki/Installing-ZSH#install-and-set-up-zsh-as-default)
3. Run `./install.sh`, which also runs `./bin/update-dotfiles`
4. Logout and log in again

## Dotfiles updater script

The `update-dotfiles` script creates symlinks pointing to the appropriate dotfiles in your home directory, so they work regardless of wherever you clone this repository and allow the files to be version controlled without having a git repo in `~`.

Most files are mirrored in terms of directory structure, except for the `hooks` folder: that folder contains shell scripts which are symlinked in the `.git/hooks` directory (without the `.sh` extension).

Additionally, if the `update-dotfiles` script is invoked with the `ZSH_CUSTOM` variable set (requires exporting it as Zsh does not forward it to scripts by default), it will create the symlinks to the respective oh-my-zsh custom zsh scripts in the provided path as opposed to `~/.oh-my-zsh/custom`.

The script is safe to run several times as it will skip configuration it has already detected. In fact, it is recommended to periodically re-run it, as it updates plugins and adds symlinks to files added since the last time running the file. By default, the `post-write` hook (which runs after executing a rebase, such as when using `git pull --rebase`) runs `update-dotfiles` meaning that it's sufficient to pull this repository in order to update the dotfile configuration.

You can run `./bin/update-dotfiles --help` (or `-h`) to view all available options.

## MCP configuration

[`mcp.json`](./mcp.json) is the single source of truth for the MCP servers shared between Claude Code, Codex, OpenCode and Antigravity (`agy`). [`bin/sync-mcp`](./bin/sync-mcp) renders it into:

| Tool | Output |
| ---- | ------ |
| Claude Code and Codex | `agent-marketplace/plugins/konrad/.mcp.json`, committed with `${ENV}` placeholders |
| OpenCode | the `// BEGIN GENERATED MCP` … `// END GENERATED MCP` section of `opencode.jsonc`, committed with `{env:ENV}` placeholders |
| Antigravity | `~/.gemini/config/mcp_config.json`, local only, mode `0600`, secrets expanded from the environment |

`bin/update-dotfiles` runs `bin/sync-mcp --repo --local` on every update, so a change to `mcp.json` propagates to all four tools. Servers whose environment variables are not set are skipped with a warning in the Antigravity config only; the committed outputs always contain placeholders, and Antigravity servers which `mcp.json` does not manage are preserved. `bin/sync-mcp --check` reports drift instead of writing.

`~/.gemini/config` mixes tracked configuration with Antigravity's runtime state, so `bin/update-dotfiles` no longer symlinks the whole directory: an existing symlink there is migrated into a real directory (keeping the old one as `config.bak.<timestamp>`) and the tracked files are linked individually, like `.claude/`. `mcp_config.json` is generated locally and never linked.
