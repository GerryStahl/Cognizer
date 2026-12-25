# Cognizer

## Overview

Cognizer is a custom, local reasoning large language model constructed by this project, following the lead of the book, “Build a Reasoning Model (From Scratch)” by Sebastian Raschka. The reasoning model is built starting from the Qwen3 model. Work on this project is conducted primarily with the aid of another local model, Inkling-2-mini:latest, acting as CoPilot in Visual Code Studio. Cognizer is an experimental playground for studying agent cognition. 

## Project layout

| Path | Holds |
|---|---|
| `reasoning-from-scratch/` | a separate git clone of Sebastian Raschka's book repository (https://github.com/rasbt/reasoning-from-scratch) in which the chapters are worked through; it has its own `.git`, is git-ignored here and is not part of Cognizer's commits |
| `scripts/end_of_day.sh` | end-of-day routine (see below) |
| `src/`, `data/`, `reports/`, `documentation/` | Cognizer's own code, data, reports and background documents |

## End-of-day routine

- Run `scripts/end_of_day.sh [-m "commit message"] [-n]` (`-n` = dry run: it shows what would be committed and commits nothing). It cleans caches and `.DS_Store` files, lints and formats `src/` and `tests/` with ruff and runs pytest (both are skipped while there are no Python files or tests; the tools come from `.venv/` if present, else from the PATH), warns if code in `src/` or `scripts/` changed without a README update, then commits everything and pushes. It stops at the first failure, so nothing broken gets pushed.
- To add a Co-authored-by line to the commit, set `COMMIT_TRAILER="Co-authored-by: Name <email>"` when running it.
- `reasoning-from-scratch/` is its own clone and is skipped by the commit. The script only reports how many uncommitted changes it holds; commit them there with `git -C reasoning-from-scratch ...`. That clone's `origin` is Raschka's repository, so it cannot be pushed to it. A copy of its files (without `.github/workflows`, which GitHub accepts only with the `workflow` token scope) is on the `reasoning-from-scratch` branch of this repository.

