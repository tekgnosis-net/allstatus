# AllStatus

macOS menu bar system monitor (Swift, AppKit, macOS 12+). Independent fork of [Stats](https://github.com/exelban/stats) with calendar events in the Clock popup. `README.md` covers users, versions, upstream merges and releases. If `docs/first-release.md` exists, the first release is not finished: continue from its first unticked step.

## Names
- The public identity is AllStatus: `AllStatus.app`, `net.tekgnosis.allstatus` (and IDs under it), team `9TWPX5R6Q9`, data folder `~/Library/Application Support/AllStatus`, repository `tekgnosis-net/allstatus`.
- Internal names stay "Stats" on purpose: the `Stats/` folder, `Stats.xcodeproj`, the `Stats` scheme, Swift modules, `eu.exelban` queue labels. Renaming them makes every upstream merge conflict.
- Translation files also keep "Stats"; `localizedString()` in `Kit/helpers.swift` swaps the name at run time. Text that must say "Stats", such as the credit, must not go through it.
- What differs from Stats at run time is switched in `enum Fork` in `Kit/helpers.swift`. Keep changes to upstream code small, for the same reason.
- `Kit/scripts/install.sh` installs the original Stats. It is upstream's file, unused here and not bundled.

## Commands
| Command | What it does |
| --- | --- |
| `make archive` | SMC tests, then builds, signs and exports `build/AllStatus.app`. Enough to run it on this Mac. |
| `make build` | The same, then notarizes, staples, verifies and creates `AllStatus.dmg`. Needs the notary keychain profile. Only the fallback for releases. |
| `xcodebuild -scheme Stats -destination 'platform=macOS' -configuration Release build CODE_SIGNING_ALLOWED=NO` | Compile check without signing |
| `swiftlint lint --strict` | Style check, as in CI |
| `python3 Kit/scripts/i18n.py` | Translation check; `i18n.py fix` fills missing keys with English |
| `Kit/scripts/merge-upstream.sh` | Merges the latest Stats release; see the README |

Both `make archive` and `make build` delete `build/` first. A push to `main` runs Linter, build, i18n and a smoke test that launches the app. A job that fails with no steps and no runner was dropped because GitHub had no free Mac: rerun it.

## Rules
- Version: upstream's `MARKETING_VERSION` plus the two-digit `ALLSTATUS_REVISION` (3.1.4 + 00 = `3.1.400`). Only change the revision, with `merge-upstream.sh --bump`. Leave `MARKETING_VERSION` and `CFBundleVersion` to upstream, and do not run `make next-version`.
- Release tags are `v` plus the full version. Tags such as `v3.1.4` in this repository belong to upstream.
- Releases are built by the `release` workflow: with `RELEASE_IN_CI` set to `true`, pushing a version tag publishes one, so ask before pushing a tag. The notes come from `docs/releases/v<version>.md`. See "Releasing" in the README.
- The updater needs a GitHub release whose asset is called exactly `AllStatus.dmg`, signed by the same team as the running app.
- Always pass `-R tekgnosis-net/allstatus` to `gh`. In a fork it can pick the upstream repository. Post nothing to `exelban/stats`.
- For a change to the code, present a short design (approach, files, how it is tested) and wait for a "yes".
- Ask before publishing a release, changing GitHub settings or deleting anything.
- Update the docs in the same commit as the behaviour they describe.
- New thresholds and time limits are settings read at run time, with a default and a clamp, listed under "Advanced settings" in the README.
- Show times in the local time zone.
- No Claude attribution, `Co-Authored-By` or session links in commits or pull requests.
- Never print or commit passwords, tokens or certificates. The owner enters credentials in their own terminal.
- When reporting, separate what was verified from what was assumed.
