# git-branch-compare

A tiny, local, GitHub-style branch comparison viewer for any Git repository. Pick two branches and see the diff in your browser, with split or unified view, a file list, and word-level highlighting.

It is two files and no dependencies:

| File | Purpose |
|------|---------|
| `git-branch-compare.html` | The viewer UI (plain HTML, CSS and JS) |
| `git-branch-compare.php` | A small read-only helper that runs `git` for the UI |

> **Dev tool only.** Never deploy these files to production. The setup script adds both to `.gitignore` so they are not committed by accident.

## Features

- Compare any two local or remote branches
- `A...B` (changes on the compare branch) or `A..B` (direct difference)
- Split and unified views
- File list sidebar with filter, status badges (A / M / D / R) and `+/−` counts
- Adjustable context (3 lines, 10 lines, full file) and an ignore-whitespace option
- Rename detection
- Light and dark theme (follows your system)
- **Paste diff** mode, so you can render any `git diff` output without the PHP helper

## Requirements

- Git
- PHP 7.4 or newer (CLI is enough)
- `wget` (for the one-line install)

## Install

Run this from the root of your repository (or any folder inside it):

```bash
wget -qO- https://raw.githubusercontent.com/markjasonespelita/git-branch-compare/master/git-branch-compare-setup.sh | bash
```

This will:

1. Create `git-branch-compare.html` and `git-branch-compare.php` in the current directory.
2. Create `.gitignore` if it does not exist, or append both filenames to the bottom of the existing one. Entries that are already listed are skipped.

> **Note on `sudo`:** you do not need `sudo`. Running the installer with `sudo` makes the created files (and a new `.gitignore`) owned by `root`, which can cause permission problems when you later edit, commit or remove them. Use `sudo` only if you have a specific reason to.

## Usage

Start PHP's built-in server in the folder that contains the two files:

```bash
php -S localhost:8080
```

Then open:

```
http://localhost:8080/git-branch-compare.html
```

Choose a base branch and a compare branch, then press **Compare**.

Using a framework? Put the files in its public folder and use the framework's dev server instead (for example `php artisan serve` for Laravel with the files in `public/`). The helper walks up from its own folder until it finds `.git`, so it works from any subfolder of the repo.

### Without PHP

The page must be opened through PHP for the branch lists to load. If you only want to view a diff, generate one yourself and load it with **Paste diff…**:

```bash
git diff main...my-branch > changes.diff
```

## Uninstall

```bash
wget -qO- https://raw.githubusercontent.com/markjasonespelita/git-branch-compare/master/git-branch-compare-setup-undo.sh | bash
```

This deletes both files and removes their two lines from `.gitignore`. All other `.gitignore` entries are left untouched, and the `.gitignore` file itself is kept even if it ends up empty.

## Security

- **Local only.** The PHP helper rejects any request that does not come from `127.0.0.1` or `::1`. `ALLOW_REMOTE` is `false` by default; do not change it unless you fully understand the risk.
- **Read-only.** It only runs `git for-each-ref`, `git rev-parse` and `git diff`.
- **Validated input.** Branch names are checked against a strict pattern, may not start with `-`, and may not contain `..`. Git is called with an argument array, not a shell string, so there is no shell injection.
- **Delete before deploying.** Remove both files (or run the uninstall script) before shipping a project to a server.

Piping a script from the internet into a shell runs whatever it contains. If you prefer, download the script first, read it, then run it:

```bash
wget https://raw.githubusercontent.com/markjasonespelita/git-branch-compare/master/git-branch-compare-setup.sh
less git-branch-compare-setup.sh
bash git-branch-compare-setup.sh
```

## Troubleshooting

| Problem | Fix |
|---------|-----|
| "Backend not reachable" | Open the page through PHP (`php -S localhost:8080`), not by double-clicking the HTML file. |
| "Local access only" | You are connecting from another machine or through a proxy. Use `localhost`. |
| "No .git folder found" | The files must be inside a Git repository. |
| Branch dropdowns are empty | The repo has no commits or branches yet. |
| Remote branches are missing | Run `git fetch` first. |

## License

Add your license of choice here.