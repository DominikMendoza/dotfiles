# dotfiles

My configuration files, kept in one place and linked into `~/.config`.

## Install

The tools must already be installed. The script only creates the links.

```bash
./install.sh
```

It lists every tool in the repo. Pick a number to link `<tool>/` to
`~/.config/<tool>`, `all` to link them all, or `quit` to finish. A config
already in place is moved to `~/.local/state/dotfiles/backups/<date>/` first.
Running it again is safe: links that are already correct stay as they are.

## Layout

| Folder           | Content                                                        |
| ---------------- | -------------------------------------------------------------- |
| `claude/`        | Claude Code config, with its own installer: `claude/README.md` |
| `custom-tools/`  | Shell scripts `rgf` and `rgv`                                  |
| `vms/`           | QEMU scripts for a Windows 11 VM: `vms/README.md`              |
| Any other folder | Config of the tool with that name in `~/.config`               |

To add a tool, create a folder named as it is in `~/.config`. A new folder that
is not a `~/.config` tool goes in the exclusion list of `install.sh`.
