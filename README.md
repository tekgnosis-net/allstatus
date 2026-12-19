# AllStatus

<p align="center"><img src="docs/icon.svg" width="120" alt="AllStatus icon"></p>

macOS system monitor in your menu bar, with your calendar events in the clock.

**AllStatus is an independent fork of [Stats](https://github.com/exelban/stats) by [Serhiy Mytrovtsiy](https://github.com/exelban).** It is not affiliated with or endorsed by Stats. Almost all of the code is Serhiy's work. Please report AllStatus problems [here](https://github.com/tekgnosis-net/allstatus/issues), not to the Stats project.

<p align="center">
<img src="docs/images/clock-popup.jpeg" height="420" alt="Clock popup with calendar events">
<img src="docs/images/clock-settings.jpeg" height="420" alt="Calendar settings">
</p>

## How it differs from Stats
- The Clock popup shows the events of the selected day, from the calendars you choose (off by default).
- Updates come from the [AllStatus releases](https://github.com/tekgnosis-net/allstatus/releases).
- Remote (System Stats) is not available, because it runs on the Stats author's service.
- The public IP address is looked up through Cloudflare instead of the Stats server.
- There are no donation requests or links.

AllStatus has its own settings, data folder and fan helper, so it can be installed next to Stats.

## Installation
Download `AllStatus.dmg` from the [latest release](https://github.com/tekgnosis-net/allstatus/releases/latest), open it and move the app to the Applications folder.

### Moving from Stats
In Stats, open **Settings** and use **Export settings**. In AllStatus, open **Settings** and use **Import settings**. macOS treats AllStatus as a new app, so it asks again for permissions such as Calendar and Location.

### Uninstall
Run the uninstall script bundled with the app (requires administrator privileges to remove the SMC helper). It does not touch Stats.
```bash
sh /Applications/AllStatus.app/Contents/Resources/Scripts/uninstall.sh
```

## Requirements
AllStatus is supported on macOS 12 (Monterey) and newer.

## Features
AllStatus is an application that allows you to monitor your macOS system.

 - CPU utilization
 - GPU utilization
 - Memory usage
 - Disk utilization
 - Network usage
 - Battery level
 - Fan's control (not maintained)
 - Sensors information (Temperature/Voltage/Power)
 - Bluetooth devices
 - Multiple time zone clock
 - Calendar events in the Clock popup

## FAQs

### How do you change the order of the menu bar icons?
macOS decides the order of the menu bar items not `AllStatus` - it may change after the first reboot after installing AllStatus.

To change the order of any menu bar icon - macOS Mojave (version 10.14) and up.

1. Hold down ⌘ (command key).
2. Drag the icon to the desired position on the menu bar.
3. Release ⌘ (command key)

### AllStatus icons do not appear in the menu bar
macOS 26 introduced a new privacy control under System Settings → Menu Bar. Apps must be explicitly allowed there to display menu bar items. If AllStatus is running with at least one module active and one widget enabled, but none of its icons show up in the menu bar, this is almost certainly the cause. More details you can find [here](https://github.com/exelban/stats/issues/3120).

**Solution:** open **System Settings → Menu Bar** and toggle **AllStatus** ON.

### Desktop widgets not showing the data
Due to a problem with high data load in the system process (`chronod`) responsible for communication between the app and widgets, communication is disabled by default on the AllStatus side. To enable it, the `macOS widgets` option must be enabled in the AllStatus settings. More details you can find [here](https://github.com/exelban/stats/issues/2733).

**Solution:** open **AllStatus Settings** and toggle **macOS widgets** ON.

### Wi-Fi network name shows Unknown
macOS requires Location Services permission to read the Wi-Fi network name. If access for AllStatus is disabled, the network name may show as `Unknown` without a permission popup.

**Solution:** open **System Settings → Privacy & Security → Location Services**, make sure Location Services is enabled, and toggle **AllStatus** ON. Then quit and reopen AllStatus.

### Calendar events are not shown in the Clock module
The Clock module can show the events of your calendars under the month view. It is disabled by default: open the **Clock** module settings, enable **Show events** and select the calendars to display. macOS requires the Calendars permission for this. If access for AllStatus is disabled, the popup shows `Calendar access is not granted`.

**Solution:** open **System Settings → Privacy & Security → Calendars** and allow **Full Access** for **AllStatus**. Then quit and reopen AllStatus.

### How to reduce energy impact or CPU usage of AllStatus?
AllStatus tries to be efficient as it's possible. But reading some data periodically is not a cheap task. Each module has its own "price". So, if you want to reduce energy impact from the AllStatus you need to disable some AllStatus modules. The most inefficient modules are Sensors and Bluetooth. Disabling these modules could reduce CPU usage and power efficiency by up to 50% in some cases.

### Fan control
Fan control is in legacy mode, as it is in Stats. It works acceptably on older Macs and receives no fixes beyond what comes from upstream.

### Sensors show incorrect CPU/GPU core count
CPU/GPU sensors are simply thermal zones (sensors) on the CPU/GPU. They have no relation to the number of cores or specific cores.
For example, a CPU is typically divided into two clusters: efficiency and performance. Each cluster contains multiple temperature sensors, and AllStatus simply displays these sensors. However, "CPU Efficient Core 1" does not represent the temperature of a single efficient core—it only indicates one of the temperature sensors within the efficiency core cluster.
Additionally, with each new SoC, Apple changes the sensor keys. As a result, it takes time to determine which SMC values correspond to the appropriate sensors. 

### App crash – what to do?
First, make sure you are using the latest version. Then search the [AllStatus issues](https://github.com/tekgnosis-net/allstatus/issues?q=is%3Aissue), and if it is not there, open a [bug report](https://github.com/tekgnosis-net/allstatus/issues/new?template=bug_report.yml) with your Mac model, macOS version, AllStatus version, steps to reproduce and the crash report from Console.

### External API
AllStatus does not collect any telemetry or analytics. The external requests it makes by itself are:

- https://api.github.com – For update checks; updates are downloaded from GitHub
- https://one.one.one.one – Cloudflare, for retrieving the public IPv4 and IPv6 addresses and country

If you have concerns about these requests, you can block these servers with a network filtering app such as Little Snitch. This disables update checks and prevents the Network module from displaying your public IP address.

## Advanced settings
These have no switch in the app. Set them in Terminal and restart AllStatus.

| Key | Default | Meaning |
| --- | --- | --- |
| `Network_publicIPHost` | `https://one.one.one.one/cdn-cgi/trace` | Public IP service. Must be `https` and answer with `ip=` and `loc=` lines, as Cloudflare's `/cdn-cgi/trace` does. |
| `Network_publicIPTimeout` | `10` | Seconds to wait for it (1–60). |

```bash
defaults write net.tekgnosis.allstatus Network_publicIPTimeout -int 5
```

## Development
The user-visible identity (name, bundle IDs, data folder, helper, icon, update feed) is AllStatus. Internal names stay as they are in Stats (the `Stats/` folder, `Stats.xcodeproj`, the `Stats` scheme, Swift modules, queue labels), because that is what lets upstream releases merge without conflicts. Please keep it that way. Translations also keep the name "Stats"; `localizedString()` replaces it at run time.

### Versions
The version is the upstream version followed by two digits for the AllStatus revision: `3.1.400` is the first AllStatus release based on Stats 3.1.4, `3.1.401` the second. The revision is `ALLSTATUS_REVISION` in the project's build settings.

### Merging a new Stats release
```bash
Kit/scripts/merge-upstream.sh            # latest Stats release, or name one: v3.1.5
```
The script merges the release, resets the revision to `00` and commits. It stops if there are conflicts, or if the new code brings in upstream identifiers or servers; fix those and run it again with `--continue`. It never pushes.

After a push to `main`, the `smoke test` workflow builds the app, checks its names, versions and servers, launches it on an Apple silicon GitHub Mac and keeps screenshots of it. The other Mac checks and releases run on Intel ones, which GitHub has more of.

| Variable | Default | Meaning |
| --- | --- | --- |
| `UPSTREAM_URL` | `https://github.com/exelban/stats.git` | Repository to merge from |
| `ALLOW_LEAKS` | `0` | `1` commits even if upstream names or servers were found |

### Releasing
Releases are built by the `release` workflow on a GitHub Mac. It uses an Intel one (`macos-26-intel`), because GitHub is often short of Apple silicon Macs; the app is built for both:
1. For a second release of the same Stats version, run `Kit/scripts/merge-upstream.sh --bump`.
2. Write the release notes in `docs/releases/v<version>.md`, commit and push to `main`. Wait until the checks are green.
3. Optional: do a dry run. It checks the Apple login, then builds and signs the app, but does not notarize or publish it. The DMG is attached to the run.
   ```bash
   gh workflow run release.yaml -R tekgnosis-net/allstatus --ref main -f dry_run=true
   ```
4. Push the tag. This builds, notarizes and publishes the release:
   ```bash
   git tag v3.1.400 && git push origin v3.1.400
   ```

The tag must be `v` plus the app version, and the file is called `AllStatus.dmg`; the updater relies on both. The workflow stops if the tag and the version differ or the notes are missing. The updater only installs builds signed by the same team as the running app. If GitHub has no free Mac, the job is dropped without publishing anything: rerun it.

The workflow needs the repository variable `RELEASE_IN_CI` set to `true` and these secrets:

| Secret | Value |
| --- | --- |
| `DISTRIBUTION_CERTIFICATE` | Developer ID Application certificate and private key, as a base64-encoded `.p12` file |
| `DISTRIBUTION_CERTIFICATE_PASSWORD` | Password of the `.p12` file |
| `APPLE_ID` | Apple ID used for notarization |
| `APPLE_TEAM_ID` | Team ID of the certificate |
| `APPLE_APP_SPECIFIC_PASSWORD` | App-specific password of that Apple ID |

#### On your own Mac
The fallback needs Xcode and the Developer ID Application certificate. Store the notarization credentials once:
```bash
xcrun notarytool store-credentials AC_PASSWORD --apple-id <apple-id> --team-id <team-id>
```
While `RELEASE_IN_CI` is `true`, creating the tag also starts the workflow, so set it to `false` first. Then:
```bash
make build                               # build, notarize, staple, verify, create AllStatus.dmg
gh release create v3.1.400 AllStatus.dmg -R tekgnosis-net/allstatus --target main --title v3.1.400 --notes-file docs/releases/v3.1.400.md
```
Keep `-R` and `--target`: in a fork, `gh` can otherwise pick the Stats repository. `NOTARY_PROFILE` selects another keychain profile (default `AC_PASSWORD`).

## Supported languages
- English
- Polski
- Українська
- Русский
- 中文 (简体) (thanks to [chenguokai](https://github.com/chenguokai), [Tai-Zhou](https://github.com/Tai-Zhou), and [Jerry](https://github.com/Jerry23011))
- Türkçe (thanks to [yusufozgul](https://github.com/yusufozgul) and [setanarut](https://github.com/setanarut))
- 한국어 (thanks to [escapeanaemia](https://github.com/escapeanaemia) and [iamhslee](https://github.com/iamhslee))
- German (thanks to [natterstefan](https://github.com/natterstefan) and [aneitel](https://github.com/aneitel))
- 中文 (繁體) (thanks to [iamch15542](https://github.com/iamch15542) and [jrthsr700tmax](https://github.com/jrthsr700tmax))
- Spanish (thanks to [jcconca](https://github.com/jcconca))
- Vietnamese (thanks to [HXD.VN](https://github.com/xuandung38))
- French (thanks to [RomainLt](https://github.com/RomainLt))
- Italian (thanks to [gmcinalli](https://github.com/gmcinalli))
- Portuguese (Brazil) (thanks to [marcelochaves95](https://github.com/marcelochaves95) and [pedroserigatto](https://github.com/pedroserigatto))
- Norwegian Bokmål (thanks to [rubjo](https://github.com/rubjo))
- 日本語 (thanks to [treastrain](https://github.com/treastrain))
- Portuguese (Portugal) (thanks to [AdamModus](https://github.com/AdamModus))
- Czech (thanks to [mpl75](https://github.com/mpl75))
- Magyar (thanks to [moriczr](https://github.com/moriczr))
- Bulgarian (thanks to [zbrox](https://github.com/zbrox))
- Romanian (thanks to [razluta](https://github.com/razluta))
- Dutch (thanks to [ngohungphuc](https://github.com/ngohungphuc))
- Hrvatski (thanks to [milotype](https://github.com/milotype))
- Danish (thanks to [casperes1996](https://github.com/casperes1996) and [aleksanderbl29](https://github.com/aleksanderbl29))
- Catalan (thanks to [davidalonso](https://github.com/davidalonso))
- Indonesian (thanks to [yooody](https://github.com/yooody))
- Hebrew (thanks to [BadSugar](https://github.com/BadSugar))
- Slovenian (thanks to [zigapovhe](https://github.com/zigapovhe))
- Greek (thanks to [sudoxcess](https://github.com/sudoxcess) and [vaionicle](https://github.com/vaionicle))
- Persian (thanks to [ShawnAlisson](https://github.com/ShawnAlisson))
- Slovenský (thanks to [martinbernat](https://github.com/martinbernat))
- Thai (thanks to [apiphoomchu](https://github.com/apiphoomchu))
- Estonian (thanks to [postylem](https://github.com/postylem))
- Hindi (thanks to [patiljignesh](https://github.com/patiljignesh))
- Finnish (thanks to [eightscrow](https://github.com/eightscrow))
- Bengali (thanks to [adnan29979](https://github.com/adnan29979))
- Tamil (thanks to [sabapathy7](https://github.com/sabapathy7))

Translations are shared with Stats. Please contribute them [there](https://github.com/exelban/stats), so both projects benefit.

## License
[MIT License](LICENSE). Copyright (c) 2019 Serhiy Mytrovtsiy; AllStatus changes copyright (c) 2026 tekgnosis-net.
