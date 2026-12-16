# First build and release

Progress list for the first signed build on a Mac and the first public release, `v3.1.400`. Tick steps as they are done, and delete this file (and its mention in `CLAUDE.md`) after the last one.

**State on 2026-12-16:** the rename is complete on `main`. On a GitHub Mac, the unsigned app builds, launches, shows its readings and uses its own data folder. On the owner's Mac, `make archive` signs with the real certificate, and the app runs next to Stats. Calendar events, the public IP address and desktop widgets work. `make build` produces a notarized app and `AllStatus.dmg`. The fan helper, and exporting and importing settings, were skipped and are untested.

Steps marked **(owner)** need the owner: a password, a macOS prompt, a GitHub setting or a look at the screen.

## 1. Repository
- [x] **(owner)** On GitHub, under Settings → General, rename the repository to `allstatus`, make `main` the default branch and enable Issues. Never create another repository called `stats` in this account; that would break the redirects.
- [x] In this checkout: `git remote set-url origin https://github.com/tekgnosis-net/allstatus.git`, then `git fetch origin && git switch main && git pull`. Stop and ask if the working tree is not clean.

## 2. Build and install
- [x] `xcodebuild -version` works, and `security find-identity -v -p codesigning` lists a `Developer ID Application` certificate for team `9TWPX5R6Q9`.
- [x] `make archive`. If signing fails, show the exact error and propose a fix before editing the project. Product → Archive in Xcode is the fallback.
- [x] Check the result; the ID must be `net.tekgnosis.allstatus` and the version `3.1.400`:
  ```bash
  codesign --verify --deep --strict --verbose=2 build/AllStatus.app
  /usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' -c 'Print CFBundleShortVersionString' build/AllStatus.app/Contents/Info.plist
  ```
- [x] Copy it to Applications and open it: `ditto build/AllStatus.app /Applications/AllStatus.app && open /Applications/AllStatus.app`. Leave Stats installed and running.

## 3. Test
- [x] Both apps run at the same time, with no AllStatus report in `~/Library/Logs/DiagnosticReports`.
- [x] **(owner)** Clock → Show events asks for calendar access, then shows the events.
- [x] **(owner)** The Network popup shows the public IP address.
- [x] **(owner)** Desktop widgets show data after enabling "macOS widgets" in Settings.
- [x] **(owner)** The fan helper installs and works, if this Mac has fans. Skipped on 2026-12-16: the owner leaves the fans to macOS, so the helper is untested.
- [x] **(owner)** Optional: Export settings in Stats, then Import settings in AllStatus. Skipped on 2026-12-16: the settings were copied directly, so both buttons are untested.

## 4. Release
- [x] **(owner)** In a separate terminal, store the notarization credentials. It asks for an app-specific password from account.apple.com:
  ```bash
  xcrun notarytool store-credentials AC_PASSWORD --apple-id <apple-id> --team-id 9TWPX5R6Q9
  ```
- [x] `make build`, then `spctl -a -t exec -vv build/AllStatus.app` must say `accepted` and `Notarized Developer ID`.
- [x] **(owner)** Build releases on GitHub instead of this Mac: add the five secrets listed under "Releasing" in the README.
- [x] Dry run of the `release` workflow: download its DMG and check the signature, ID, version and architectures.
- [x] Set the repository variable `RELEASE_IN_CI` to `true`.
- [x] After the owner agrees, publish `v3.1.400`. Done on 2026-12-17 from the local `make build`, because GitHub had no free Mac; later releases come from the `release` workflow.
- [x] Download `AllStatus.dmg` from the release page and check that it installs and opens.
- [x] In AllStatus, check for updates: it must report that it is up to date, without an error.
