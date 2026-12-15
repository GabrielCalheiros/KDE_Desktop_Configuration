# Git Multi-Repository Workflow (`~/Documentos/`)

This guide documents how personal and organization Git repositories under `~/Documentos/` are organized, synchronized, and prepared for optional automated `git pull` on boot in EndeavourOS.

> [!IMPORTANT]
> Operational scripts and credentials live **outside** this repository, in `~/Documentos/00_GESTAO_PROJETOS/`. Never copy `.env` or any Personal Access Token (PAT) into `KDE_Desktop_Configuration`.

---

## 1. Directory Organization

- **`~/Documentos/<repo>/`**: Individual Git repositories (personal and organization).
- **`~/Documentos/00_GESTAO_PROJETOS/`**: Central management hub (outside any repository):
  - `scripts/git_batch_common.py` — Shared discovery, `.env` loader, lock, `GIT_ASKPASS` helper, and sanitized logger.
  - `scripts/git_pull_all.py` — Conservative fast-forward pull across all valid repositories.
  - `scripts/git_push_all.py` — Conservative push of committed local branches.
  - `logs/` — Daily sanitized logs (`git_pull_YYYY-MM-DD.log`, `git_push_YYYY-MM-DD.log`) and lockfile (`.git_batch.lock`).
  - `.env` — Local file with `0600` permissions containing the GitHub PAT (never tracked, never committed).

---

## 2. Automatic Repository Discovery

Both scripts dynamically scan immediate child directories of `~/Documentos/`:
- **Included:** Any immediate subdirectory containing `.git`.
- **Ignored:** `00_GESTAO_PROJETOS`, standalone files (e.g. `fonts.zip`), hidden/environment folders, and directories without `.git` (e.g. `Batch_Editing_SVG_Map_Scripts`).
- New repositories cloned into `~/Documentos/` are discovered automatically without editing a hardcoded list.

---

## 3. Authentication Priority & Security

The automation scripts preserve existing Git authentication mechanisms in the following order, **never** overriding a working native mechanism with `GIT_ASKPASS`:

1. **SSH remotes (`git@github.com:...` / `ssh://...`):** Uses native SSH (`ssh_nativo`).
2. **IDE / Environment `GIT_ASKPASS` or `SSH_ASKPASS`:** Preserved automatically when running inside an integrated terminal (e.g., Antigravity IDE / VS Code).
3. **Git `credential.helper`:** Preserved automatically if configured (`git config --global credential.helper ...`).
4. **GitHub CLI (`gh auth status`):** Used automatically if `gh` is installed and authenticated.
5. **`.env` PAT fallback (optional):** Only used for `https://` remotes when none of the above is available.

If using the optional `.env` fallback:
- Store the token in `~/Documentos/00_GESTAO_PROJETOS/.env` with `chmod 600`.
- Required format: `git_PAT=<TOKEN>` (or `GITHUB_PAT=...`, `GH_TOKEN=...`, `GITHUB_TOKEN=...`). Lines using `:` or invalid formats are rejected.
- The Python scripts read `.env` directly without shell `source`/`eval`, pass the token via a temporary `0700` `GIT_ASKPASS` script (deleted immediately after execution), and redact any token or credentialed URL from logs.
- **Note:** For unattended `systemd --user` runs outside the IDE, configure either a persistent `credential.helper` (e.g., `libsecret` / `gh auth`) or a valid `KEY=VALUE` PAT in `.env`.

---

## 4. Pull vs. Push Policies

| Aspect | `git_pull_all.py` | `git_push_all.py` |
|---|---|---|
| **Goal** | Update clean local repos from remote | Publish committed local work |
| **Strategy** | `git pull --ff-only` only (never merge/rebase) | `git push origin HEAD` (no `--force`, no `--tags`) |
| **Dirty working tree / index** | Skipped (`IGNORADO_ALTERACOES_LOCAIS`) | Skipped (`IGNORADO_ALTERACOES_LOCAIS`) |
| **Missing upstream** | Skipped (`IGNORADO_SEM_UPSTREAM`) | `git push -u origin HEAD` only if remote branch does not exist |
| **Diverged history** | Skipped (`IGNORADO_DIVERGENCIA`) | Skipped (`IGNORADO_DIVERGENCIA`) |
| **Concurrency** | Protected by `fcntl.flock` on `logs/.git_batch.lock` | Protected by `fcntl.flock` on `logs/.git_batch.lock` |

---

## 5. Manual Execution & Dry-Run

Both scripts can be run from any working directory:

```bash
# Simulate pull / push without modifying repositories
~/Documentos/00_GESTAO_PROJETOS/scripts/git_pull_all.py --dry-run --verbose
~/Documentos/00_GESTAO_PROJETOS/scripts/git_push_all.py --dry-run --verbose

# Target a single repository
~/Documentos/00_GESTAO_PROJETOS/scripts/git_push_all.py --repo Archive-Skrapper

# Real execution
~/Documentos/00_GESTAO_PROJETOS/scripts/git_pull_all.py
~/Documentos/00_GESTAO_PROJETOS/scripts/git_push_all.py
```

### Checking Logs

```bash
ls -lt ~/Documentos/00_GESTAO_PROJETOS/logs/
tail -n 50 ~/Documentos/00_GESTAO_PROJETOS/logs/git_pull_$(date +%F).log
```

---

## 6. Future Automation with `systemd --user` (Not Enabled by Default)

When ready to run `git_pull_all.py` automatically after login and network availability:

1. Create `~/.config/systemd/user/git-pull-all.service`:

```ini
[Unit]
Description=Pull all clean Git repositories in ~/Documentos
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/bin/python3 %h/Documentos/00_GESTAO_PROJETOS/scripts/git_pull_all.py

[Install]
WantedBy=default.target
```

2. Enable and verify (only when you choose to activate it):

```bash
systemctl --user daemon-reload
systemctl --user enable --now git-pull-all.service
systemctl --user status git-pull-all.service
```

3. To disable later:

```bash
systemctl --user disable --now git-pull-all.service
```

---

## 7. Reproducing on Another EndeavourOS Machine

1. Clone `KDE_Desktop_Configuration` and run the standard system setup (`packages/desktop_setup.sh`, `scripts/restore_xfce.sh`).
2. Clone your repositories into `~/Documentos/` and recreate `~/Documentos/00_GESTAO_PROJETOS/` (including `scripts/`).
3. Create `~/Documentos/00_GESTAO_PROJETOS/.env` with your GitHub PAT and run `chmod 600 ~/Documentos/00_GESTAO_PROJETOS/.env`.
4. Test with `git_pull_all.py --dry-run --verbose` before enabling any `systemd --user` unit.
