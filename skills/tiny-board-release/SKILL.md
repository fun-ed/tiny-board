---
name: tiny-board-release
description: Cut a TinyBoard local release: run verify/eval gates, build signed .app bundle, tag, push to fun-ed/tiny-board, and publish GitHub release without switching global gh auth.
---

# TinyBoard Release Skill

## Release Steps

1. Update version in `scripts/build-app.sh` (`CFBundleShortVersionString`, `CFBundleVersion`) and finalize `changelog.d/xxxx-<slug>.md`.
2. Run all gates:
   ```bash
   ./scripts/verify.sh
   ./scripts/eval.sh
   ./scripts/checkpoint-check.sh
   ```
3. Commit release changes cleanly (no AI attribution).
4. Create annotated tag: `git tag -a vX.Y.Z -m "TinyBoard vX.Y.Z"`.
5. Push to `fun-ed/tiny-board` using single-command token scoping (**never** run `gh auth switch` globally):
   - Export token temporarily inside the command for HTTPS `credential.helper`.
   - Push `main` and tag `vX.Y.Z`.
6. Create GitHub release with `GH_TOKEN="$(gh auth token -u fun-ed)" gh release create vX.Y.Z --title "TinyBoard vX.Y.Z" --notes-file ...`.
7. Optionally archive `build/TinyBoard.app` as a zip asset (`ditto -c -k --keepParent build/TinyBoard.app build/TinyBoard-vX.Y.Z-arm64.zip`) and upload to the release.
