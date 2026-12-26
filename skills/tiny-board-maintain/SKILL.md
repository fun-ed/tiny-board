---
name: tiny-board-maintain
description: Routine maintenance for TinyBoard: dependency-free SwiftPM health, toolchain upgrades, lint/eval drift, and docs/changelog hygiene.
---

# TinyBoard Maintenance Skill

## Routine Checklist

1. Verify local Swift / Xcode version matches `docs/plan.md`.
2. Run `./scripts/verify.sh`, `./scripts/eval.sh`, and `./scripts/checkpoint-check.sh`.
3. Confirm `Package.swift` remains free of unnecessary third-party dependencies.
4. Check `git status` and `git worktree list` to ensure no stray worktrees or build artifacts are tracked.
5. Verify `docs/architecture.md`, `docs/user-manual.md`, and `skills/` stay aligned with current shortcut keys and tool behavior.
6. Record durable changes in `changelog.d/xxxx-<slug>.md` and `.agents/task/`.
