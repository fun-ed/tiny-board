---
name: tiny-board-patch
description: Minimal, surgical hotfix workflow for TinyBoard bugs or regressions.
---

# TinyBoard Patch Skill

## Workflow

1. Reproduce the bug with a focused unit test in `Tests/TinyBoardTests/` (or clear manual repro steps in `.agents/task/`).
2. Apply the smallest root-cause fix — avoid unrelated refactors.
3. Run `./scripts/verify.sh` and `./scripts/eval.sh` (confirm zero new warnings or regressions).
4. Document the patch in `changelog.d/xxxx-<slug>.md` and `.agents/review/`.
5. Commit cleanly and follow `tiny-board-release` if shipping a patch version (`vX.Y.Z`).
