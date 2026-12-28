---
name: tiny-board-release
description: Cut a TinyBoard local release: sync AppInfo/build version, run verify/eval gates, build signed .app bundle with AppIcon.icns, install to /Applications, tag, push to fun-ed/tiny-board, and publish GitHub release without switching global gh auth.
---

# TinyBoard Release Skill

## Release Steps

1. Update version in **both** `Sources/TinyBoard/Models/AppInfo.swift` (`defaultVersion`) and `scripts/build-app.sh` (`VERSION`, `BUILD_NUMBER`), and add `changelog.d/xxxx-<slug>.md`.
2. Run all gates:
   ```bash
   ./scripts/verify.sh
   ./scripts/build-app.sh
   ./scripts/eval.sh
   ./scripts/checkpoint-check.sh
   ```
   (`build-app.sh` automatically regenerates `Resources/AppIcon.icns` and embeds `CFBundleIconFile = AppIcon`.)
3. Install locally to `/Applications/TinyBoard.app` and relaunch to verify runtime behavior.
4. Commit release changes cleanly (no AI attribution) and create annotated tag: `git tag -a vX.Y.Z -m "TinyBoard vX.Y.Z"`.
5. Push to public repo `fun-ed/tiny-board` using single-command token scoping (**never** run `gh auth switch` globally).
6. Zip `build/TinyBoard.app` (`ditto -c -k --keepParent build/TinyBoard.app build/TinyBoard-vX.Y.Z-arm64.zip`) and publish with:
   `GH_TOKEN="$(gh auth token -u fun-ed)" gh release create vX.Y.Z build/TinyBoard-vX.Y.Z-arm64.zip --repo fun-ed/tiny-board --title "TinyBoard vX.Y.Z" --notes-file changelog.d/xxxx-<slug>.md`.
