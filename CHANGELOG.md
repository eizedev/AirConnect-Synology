# Changelog

Changes to the **AirConnect-Synology packaging** — installer scripts, build pipeline,
config handling. For changes to `airupnp`/`aircast` themselves, see the upstream
[AirConnect CHANGELOG](https://github.com/philippe44/AirConnect/blob/master/CHANGELOG)
(bundled in each release). Format loosely follows
[Keep a Changelog](https://keepachangelog.com/en/1.0.0/). Entries before 1.11.3 are
condensed from the [GitHub Releases](https://github.com/eizedev/AirConnect-Synology/releases)
history, which remains the canonical source for full release notes. Issue/discussion
links are included where a change traces back to one, so reports stay findable.

The first sentence of each entry in the newest release section becomes the "What's New"
text Package Center shows for an update (see `src/dsm7/info_changelog.sh`), so lead with
what changes for the person installing it. Only the Keep a Changelog categories
(`Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`) and `Known issues`
are used; changes that don't affect the installed package go under `### Internal`, which
is left out of that text like any other subsection.

## [Unreleased]

## [1.12.8-20261223] - 2026-12-23

### Changed

- **The help link in Package Center now opens the new documentation website at
  airconnect-synology.eize.dev.**
- **"What's New" now also lists the changes of AirConnect versions that were skipped between
  two packages.** It showed only the bundled version's own entries, so an update from 1.12.5
  to 1.12.8 would have left out 1.12.6 and 1.12.7.

### Internal

- The documentation moved from the README and `doc/` to a website built with Zensical
  from `docs/` and published on GitHub Pages; the README is now a short introduction with
  a quick start. The Jekyll page built from the README (`_config.yml`) is gone.
- CI starts `airupnp` and `aircast` (x86 builds) and stops the release when one does not
  stay up or reports another version than the package. After an update pull request is
  merged, all checks run before the release is tagged. Both programs that CI starts and
  those it packages come from the new `fetch-upstream.sh`, which checks the download first.
  These changes and the "What's New" one are shared with SpotConnect-Synology.

## [1.12.5-20261213] - 2026-12-13

**Bundled AirConnect 1.12.5.** The changes below come from it; smaller ones are in the
[upstream CHANGELOG](https://github.com/philippe44/AirConnect/blob/master/CHANGELOG) and its
commit history.

### Changed

- **airupnp now stops the AirPlay stream when a UPnP speaker unexpectedly reports that it
  has no media.**

### Fixed

- **aircast now remembers a volume change made on the Chromecast device itself.**

### Known issues

- **On DSM 7, a Chromecast device that briefly stops announcing itself on the network
  disappears from the AirPlay list until it announces itself again.** aircast has a ping
  check that should keep such a device. AirConnect 1.12.5 adds a way to ping without root,
  but DSM does not allow that for any user by default (`net.ipv4.ping_group_range` is
  `1 0`, measured on a DS923+ with DSM 7.4.1), and the package runs as its own user. So
  this stays as it was before 1.12.5.

### Internal

- The stale bot only closes issues labelled `needs-info`, that is issues waiting on the
  reporter. It had closed tracked work and parked defects, including
  [#284](https://github.com/eizedev/AirConnect-Synology/issues/284), which is reopened.

## [1.12.4-20261017] - 2026-10-17

**Synology Routers get their own packages:** `AirConnect-srm-arm-*.spk` (RT2600ac, MR2200ac,
RT1900ac, WRX560) and `AirConnect-srm-aarch64-*.spk` (RT6600ax), for SRM 1.3 or later. On a
router, use these instead of the `dsm7-*` packages; see
[doc/ARCHITECTURES.md](doc/ARCHITECTURES.md#synology-router-srm).

### Added

- **Separate packages for Synology Routers.** `AirConnect-srm-arm` (and `srm-arm-static`) for
  RT2600ac, MR2200ac, RT1900ac and WRX560, and `AirConnect-srm-aarch64` (and
  `srm-aarch64-static`) for RT6600ax, requiring SRM 1.3 or later. The NAS packages required
  DSM 7.0, which an SRM 1.x router never meets, so package sources that compare versions did
  not offer AirConnect on routers ([#275](https://github.com/eizedev/AirConnect-Synology/issues/275)).
  On a router, install the `srm-*` package from now on; the NAS packages no longer list the
  router platforms.

### Fixed

- **Updates work on Synology Routers again.** An update on SRM stopped with "airconnect.conf
  could not be saved for the update", because SRM does not provide the folder DSM offers for
  that; the config is now parked in `/tmp` there. Routers on 1.12.4-20260928 can update
  directly, no reinstall needed ([#277](https://github.com/eizedev/AirConnect-Synology/issues/277)).

### Internal

- A merged pull request that changes `upstream.json` without changing the upstream version
  or checksum - such as a fix for an upstream tag that moved - updates the pin without
  publishing a release. The upstream bump pull request says when only the tag changes and
  when the pinned tag has no release any more, which breaks every build until it is merged
  ([#271](https://github.com/eizedev/AirConnect-Synology/issues/271)).

## [1.12.4-20260928] - 2026-09-28

### Fixed

- **"What's New" lists this release's changes.** The first upload of 1.12.4-20260928
  showed those of 1.11.3-20260920, because an automatically published release was built
  from the commit before its `CHANGELOG.md` section was added. This release was published
  again with the fixes below.
- **An update stops when it cannot save or restore your settings, instead of reporting
  success without them.** It already refused when `airconnect.conf` was missing, but not
  when copying it failed, for example on a full volume. DSM now shows a message asking for
  an uninstall and reinstall, and the installed version stays. Tested on a DS923+ with
  DSM 7.4.1 ([#259](https://github.com/eizedev/AirConnect-Synology/issues/259)).
- **Package Center shows AirConnect as running whenever it runs, and Stop always works.**
  Without its config file the package was shown as stopped while `airupnp` and `aircast`
  kept running, and neither Stop nor Run could do anything about it. An update in that
  state showed the wrong error. Only starting needs the config now. Tested on a DS923+
  with DSM 7.4.1, including Repair, which in that state only retries the start.
- **Run after a crash of one of the two services no longer starts the other one twice.**
  Whatever is still running is stopped first.
- The running check no longer counts other processes whose command line merely contains
  `airupnp` or `aircast`, for example someone viewing a log file of that name.

### Internal

- The weekly upstream check names the package after the version in the upstream asset
  name, not the upstream tag, and warns in the bump pull request when the two disagree or
  the version would not go up
  ([#256](https://github.com/eizedev/AirConnect-Synology/issues/256)).
- The GitHub release text names the upstream version rather than its tag.
- `tests/upgrade_state.sh` empties the package directory between `preupgrade` and
  `postupgrade`, as DSM does, and covers a config that cannot be saved or restored.
- `tests/start_stop_status.sh` runs `status`/`stop`/`start` against broken states in CI.
- `start-stop-status` read the package name with `awk '{print tolower($_)}'`, which only
  works by accident in gawk, mawk and BusyBox; it uses `$0` like the other scripts.
- `doc/CONVENTIONS.md` now carries the checklist to go through before releasing anything
  that touches installation state - which release people update from, what happens when a
  setting's line is missing, what a wizard's default does to an installation that already
  has the feature on, and updating from an old release before tagging. Written after an
  update switched the shared-folder links off by itself, which the first of those
  questions would have caught.

## [1.11.3-20260920] - 2026-09-20

### Fixed

- **Updating could switch off the shared-folder links on its own.** The update wizard
  worked out whether they are currently on by reading
  `AIRCONNECT_SHARED_FOLDER_LINKS_ENABLED` from the installed config - but an
  installation older than that setting has no such line, and a missing line was read as
  "off". The checkbox then came up unticked, and `postupgrade` took that as a decision:
  it wrote `0` and removed the links from the `airconnect` shared folder. This hit every
  installation updating from `1.11.3-20260916` or older, which is where the shared folder
  was created unconditionally, so exactly those installations that were using it.
  Measured on a DS923+ (DSM 7.4.1) updating `1.11.3-20260916` to `1.11.3-20260919`.

  The wizard now reads the config first, and where the setting is absent looks at the
  shared folder itself - `airconnect.conf`, `config.xml`, `config-cast.xml` or the
  logfile being there means the installation is using it. If neither answers the
  question, the wizard shows no checkbox at all, so nothing is submitted for it and the
  existing setting is kept. `postupgrade` falls back to the value in the config it just
  restored rather than to `0`, and logs what it decided and why.

  Two more updates of the same kind: an update now refuses, with a message saying to
  uninstall and install again, when the installed package has no config for its settings
  to be carried over from; and a config too old to carry `AIRCAST_ENABLED`/`AIRUPNP_ENABLED`
  gets both enabled rather than an empty value, which would have left the package
  installed but starting nothing. `tests/upgrade_state.sh` checks all of these against
  prepared installations, in CI as well.

  If an earlier update already switched this off, see
  [The shared-folder links are gone after an update](doc/TROUBLESHOOTING.md#the-shared-folder-links-are-gone-after-an-update).

- The package version and the release tag are read from the same field of `upstream.json`
  ([#246](https://github.com/eizedev/AirConnect-Synology/issues/246)). The build took the
  version from the pinned `tag` while the release tag is built from `version`; both hold
  the same string for every release so far, so no published package is affected, but an
  upstream tag that differs from its version - as SpotConnect already publishes - would
  have shipped a package whose version disagreed with its own git tag.

### Internal

- `build.sh` lists the packages it built instead of printing an example filename with the
  architecture and version typed into it, and declares `sh` rather than `bash`, which is
  what it is checked as and what it uses.
- Issues labelled `upstream` are exempt from the stale bot
  ([#247](https://github.com/eizedev/AirConnect-Synology/issues/247)). An issue that waits
  on a fix in philippe44/AirConnect can sit for months through nobody's fault, and the bot
  closes issues 5 days after marking them stale.
- Added [doc/CONVENTIONS.md](doc/CONVENTIONS.md), describing the packaging conventions
  this repository follows and which of them are deliberately shared with the sibling
  project SpotConnect-Synology, so a fix found on real hardware in one of them can move
  to the other without rediscovering how the other is built.

- `src/dsm7/info_changelog.sh` no longer hardcodes anything AirConnect-specific (package
  and upstream names and changelog URLs are arguments), and it now includes only an
  allowlist of subsections instead of skipping just `Internal`, so SpotConnect-Synology
  can use the identical file. The generated text for this project is unchanged.
- The dsm7 Makefile no longer repeats names and URLs that `INFO` already has: the package
  name, both repo URLs and the upstream name are read from `package`, `distributor_url`
  and `maintainer_url`, and changelog links use `blob/HEAD` instead of a branch name. The
  bundled upstream `LICENSE` now comes from the pinned release tag like the `CHANGELOG`
  does, rather than from upstream's `master`.

## [1.11.3-20260919] - 2026-09-19

### Added

- Package Center now shows a "What's New" text for this package when an update is
  available through a package source. It is generated at build time from this file (the
  first sentence of each entry, leaving out the `Internal` section) plus upstream's
  CHANGELOG entries for the bundled AirConnect version, followed by links to both full
  changelogs. Previously the field was simply empty.
- Releases now include a `SHA256SUMS` file alongside the `.spk` packages, so a download
  can be checked for corruption or tampering in transit. See the README's Quick start
  section for the verification command.

### Changed

- More Synology models can now find this package in Package Center. The DSM 7
  architecture matrix was re-verified against SynoCommunity's `spksrc` reference
  ([#222](https://github.com/eizedev/AirConnect-Synology/issues/222)), adding devices
  that previously couldn't see it at all: **DS925+, DS1525+, DS1825+, RS2825RP+,
  RS2423RP+II** (`v1000nk`), **DS725+** (`r1000nk`), **DS425+, DS225+, FS200T**
  (`geminilakenk`), and the routers **WRX560** (`hawkeye`) and **RT6600ax** (`cypress`).
  Also fixed a duplicate `ipq806x` entry and normalized casing.
- The separate `armv6` package is gone; use `armv5` instead (shipped up to and including
  `1.11.3-20260917`). It wasn't a mistake - upstream added a real `armv6` binary in
  AirConnect 1.0.9 - but no Synology device is actually ARMv6 (Kirkwood devices are
  ARMv5), so it declared the same platform codes as `armv5` with no verified
  guarantee the ARMv6 binary even runs on that hardware. Open an issue if you
  specifically need `armv6` back.
- The bundled upstream `CHANGELOG` now comes from the pinned AirConnect release tag
  rather than upstream's `master` branch, so it always matches the bundled binaries.

### Fixed

- **Stopping the package could never work on Synology routers (SRM).** `get_pid()` read
  the PID from a fixed column of `ps` output, but the two platforms disagree about which
  column that is: DSM's `ps aux` prints `USER` first and `PID` second, while the BusyBox
  `ps` used on SRM prints `PID USER VSZ STAT COMMAND`. On a router the stop path
  therefore passed a _username_, not a PID, to `kill`, so neither the `SIGTERM` step nor the `SIGKILL`
  escalation could ever match a process, and the package reported "still running".
  Measured on an RT2600ac (SRM 1.3.2, BusyBox v1.16.1): the old code extracts `root`
  where a PID was expected. The `ps` invocation and its PID column are now determined
  together.
- On SRM, the process lookup now uses `ps w` rather than bare `ps`. BusyBox truncates the
  command line to 78 characters without it (measured: 78 → 131), and the lookup matches
  on the package's full install path, which together with its arguments can run past that
  limit and silently stop matching.

  DSM behaviour is unchanged by both fixes: `ps aux` is still preferred and still read
  from column 2. `ps w` is only ever reached where `ps aux` is rejected, because on DSM
  `ps w` succeeds but lists only the current terminal's processes. Verified on DS923+
  (DSM 7.4.1), DS415+ (DSM 7.1.1) and RT2600ac: each picks the expected invocation and
  extracts a numeric PID.

### Internal

Repository, CI and documentation changes with no effect on the installed package.

- The README now points at
  [SpotConnect-Synology](https://github.com/eizedev/SpotConnect-Synology), a sibling
  package that makes the same speakers appear as real Spotify Connect devices. It is a
  genuinely different thing rather than an alternative - with AirConnect the phone stays
  in the audio chain, with SpotConnect the NAS holds the stream - and the two run side by
  side, so the note explains the difference rather than just linking.
- A release tag ending in `-pre`, `-rc*`, `-beta*` or `-alpha*` is now published as a
  GitHub pre-release automatically. Useful for putting a build in front of people without
  it being picked up as the current version - `/releases/latest`, the release badges and
  package-source feeds all skip pre-releases. Existing tags are unaffected: every tag this
  project has ever used still publishes as a full release.
- Replaced Codacy (never actually configured, heavily overlapped with the existing
  linting workflow) with a standalone, tokenless Semgrep scan; every third-party GitHub
  Action across all workflows is now pinned to a commit SHA rather than a mutable tag.
- A release-automation script step interpolated GitHub-provided ref data directly into
  a shell command instead of via an environment variable - not exploitable as written
  (nothing external reaches it), but a real anti-pattern worth closing rather than
  leaving in place.
- Removed an unused `secrets: inherit` on an internal, same-repo workflow call that
  doesn't reference any secrets in the first place.
- Added a one-week Dependabot cooldown before adopting newly published action versions.
- The README's lint-status badge linked to Super-Linter's generic marketplace listing
  instead of this repo's own workflow runs - fixed to link to the actual runs.

## [1.11.3-20260917] - 2026-09-17

### Changed

- The `airconnect` shared folder is no longer used by default. Editing
  `airconnect.conf`/`config.xml`/`config-cast.xml` and viewing the log over SMB without
  SSH required enabling "allow symlinks" for SMB device-wide - a security tradeoff that
  shouldn't be forced on everyone just to install this package, most of whom never touch
  either file. A new install-wizard option, **"Enable shared-folder links", off by
  default**, lets you opt in if you want that convenience; nothing is linked into the
  shared folder unless checked. Note this only controls the _links_ - the empty
  `airconnect` folder itself is still created on every install regardless of the
  checkbox (Synology's `data-share` resource provisions it unconditionally, above the
  package's own scripts, with no supported way to make that conditional - see the
  README for why, and for the manual removal steps if you don't want it at all). The
  link option reappears on every upgrade, preselected with your current choice, so it
  can be changed later without reinstalling. Confirmed working end-to-end
  over real SMB (Finder/Windows Explorer), including editing `airconnect.conf` and
  saving it back; **not** supported via File Station (doesn't display symlinks at all)
  or AFP (no equivalent setting exists there). Addresses
  [discussion #132](https://github.com/eizedev/AirConnect-Synology/discussions/132).
- Replaced the syslog-ng-based log mirror (`etc/airconnect.conf`, a static config that
  could only ever write to a hardcoded `/volume1/...` path regardless of which volume
  the package was actually installed on, at world-writable `0666`) with a plain symlink
  into the shared folder, created only when the option above is enabled. The package's
  own `log/` directory is now always readable via SSH regardless of that setting (it was
  previously owner-only `0700` for no principled reason - nothing in the log is more
  sensitive than what's already in `airconnect.conf`, which was already world-readable).
- Added an uninstall-wizard option, **off by default**, to delete the _contents_ of the
  shared folder. The folder/registration itself persists either way - Synology's
  packaging system gives no unprivileged way to remove a shared folder it created (its
  own `data-share` resource documents this as deliberate: removing a folder
  automatically "might delete the user's personal data"), so this is the most that's
  achievable without an SSH step. Also, **on every uninstall regardless of this
  setting**, `airconnect.conf` and the log are copied into the shared folder first (real
  files, not symlinks) before the package directory where they normally live is removed
  - otherwise they'd be gone with no way back even for installs that never used shared-
    folder links, unlike the old syslog-ng mirror this replaced, which kept an independent
    copy of the log for exactly this reason.

### Fixed

- `get_pid()` matched bare `airupnp`/`aircast` against the whole process table with no
  path scoping, so `stop_airconnect()` could in principle kill an unrelated process that
  merely had one of those strings somewhere in its own command line. Now matches on the
  full install path instead.
- `stop_airconnect()` sent SIGTERM, waited 10s, and would then just report "still
  running" forever if the process ignored it - never escalating, leaving the package
  stuck unable to stop, uninstall, or upgrade against a hung process. Now sends SIGKILL
  if anything's still up after the wait.
- The port-in-use check (`netstat -tln | grep :"$PORT"`) was an unanchored substring
  match: port `4915` would false-positive against an unrelated listener on `49154` or
  `49150`, refusing to start over a port that wasn't actually in use.

## [1.11.3-20260916] - 2026-09-16

Verified end-to-end on real hardware: fresh GUI install on a Synology router
(RT2600ac/SRM), and an upgrade from a real, previously-installed 1.8.3 on a DS923+
(DSM), config preserved.

### Added

- `AIRUPNP_PORTRANGE` config option: a fixed port range for airupnp's per-device
  RTP/HTTP streams, so firewall rules have something fixed to allow instead of random
  OS-assigned ports. Passed through as airupnp's `-a` flag. Default `49155:128`.
  ([#142](https://github.com/eizedev/AirConnect-Synology/issues/142))
- Automated upstream-update flow ([#19](https://github.com/eizedev/AirConnect-Synology/issues/19)):
  a weekly check opens a PR when upstream AirConnect has a new release (checksum
  pre-verified, upstream release notes attached); merging that PR automatically tags
  and publishes the next AirConnect-Synology release. No auto-merge - review and
  merging the PR is still a human decision.

### Fixed

- Package Center could report AirConnect as "stopped" while it was actually running
  (`start-stop-status` used bare `ps`, which can't see daemonized processes on DSM).
  Now probes at runtime which `ps` invocation works, since DSM and SRM need opposite
  approaches (SRM's BusyBox `ps` errors on the `aux` flag DSM requires). Likely
  explains several long-standing "shows stopped after install" reports
  ([discussion #50](https://github.com/eizedev/AirConnect-Synology/discussions/50),
  [#85](https://github.com/eizedev/AirConnect-Synology/issues/85)), though not
  confirmed retroactively for those specific reports.
- Package installation could fail outright on Synology routers (SRM) and leave the
  device unable to reinstall: every lifecycle script and `install_uifile.sh` were
  tracked in Git as non-executable, which DSM tolerates but SRM does not. Fixed for
  all scripts in both the DSM 7 and legacy DSM 5/6 packages.
- The installer's IP auto-detection crashed silently on SRM (`grep -P`, unsupported by
  BusyBox `grep`), leaving the IP field blank. Switched to the portable `sed` approach
  already used by the legacy DSM 5/6 installer.
- `preupgrade`/`postupgrade` referenced `$AIRCONNECT_USER` without ever setting it,
  sending their log output to `log/.log` instead of `log/airconnect.log`.

### Known issues

- The installer's auto-detected default IP can be wrong on multi-homed devices
  (confirmed: a router with a VPN/mesh interface as its default route got that
  interface's IP pre-filled, not its LAN IP). The field is editable, so this doesn't
  block installation. Not fixed - needs a considered choice of which interface to
  prefer on an ambiguous setup, not a quick patch.

## Earlier history (condensed from GitHub Releases)

- **1.8.3** (2024-04-03) - GitHub Actions now build and publish releases
  automatically; `airconnect.log` auto-rotates at 50MB; new
  `AIRUPNP_CONTENTLENGTH_MODE` config option; default latency lowered to `50:500`
  (existing configs not touched - update manually); fixed a corrupted-binary release
  caused by a `release-downloader` bug
  ([#107](https://github.com/eizedev/AirConnect-Synology/issues/107),
  [#108](https://github.com/eizedev/AirConnect-Synology/pull/108), thanks @seiry).
  Playback-latency work tracked in
  [#79](https://github.com/eizedev/AirConnect-Synology/issues/79).
- **1.6.3 / 1.7.0** (2024-01) - first (preliminary) GitHub Actions build automation.
- **1.2.2** (2023-10-01) - no packaging changes; tracked upstream AirConnect only.
- **1.1.0-1.1.7** (2023-04 to 2023-08) - `armv5` build re-added; upstream aircast
  volume-control fix.
- **1.0.13** (2022-12-16) - AirConnect 1.0 support
  ([#57](https://github.com/eizedev/AirConnect-Synology/issues/57)); new
  architectures `epyc7002`, `r1000`, `broadwellnkv2` (DS923+ and newer); static
  builds added for `armv5`, `armv6`, `x86`, `x86_64`.
- **0.2.51.2** (2021-11 to 2022-02) - security fix for CVE-2017-12087 (upstream);
  default AirPlay-device filter extended: Samsung HW-N950
  ([#52](https://github.com/eizedev/AirConnect-Synology/issues/52)), Devialet Expert
  Pro 140 ([#46](https://github.com/eizedev/AirConnect-Synology/issues/46)),
  Fitzwilliam ([#47](https://github.com/eizedev/AirConnect-Synology/issues/47)) -
  filter is not touched on upgrade, only on fresh installs.
- **0.2.50.5 "dsm7" series** (2021-07 to 2021-08) - the DSM 7 rewrite: packages run
  under a dedicated `airconnect` user instead of root; integrated Package Center
  install wizard; `airconnect.conf` config file; dedicated `airconnect` shared folder
  for log/config access via File Station
  ([#22](https://github.com/eizedev/AirConnect-Synology/issues/22),
  [#16](https://github.com/eizedev/AirConnect-Synology/issues/16)). Breaking change -
  required uninstalling the old package first.
- **0.2.43.x - 0.2.44.x** (2021-01 to 2021-03) - `v1000`/`geminilake`/`purley`
  architecture support (DS1821+, DS1621+, and newer Celeron/Xeon models); local
  network interface detection fixes
  ([#11](https://github.com/eizedev/AirConnect-Synology/issues/11)); startup
  device-redetection removed pending a better fix
  ([#16](https://github.com/eizedev/AirConnect-Synology/issues/16)); log size cap
  lowered to 10MB; fixed a bug where Chromecast devices would disappear.
- **0.2.41.0** (2020-12-09) - default filter added for Sonos devices with native
  AirPlay support, to stop them appearing twice (the `FILTER_AIRPLAY2_DEVICES`
  mechanism still in use today;
  [#7](https://github.com/eizedev/AirConnect-Synology/issues/7), thanks
  @nathangoodman).
- **0.2.28.x** (2020-10-28) - `aarch64-static`/`arm-static` builds added.
- **0.2.26.0 → 0.2.26.1** (2020-05-26/28) - a same-week regression: low-privileged-user
  installs core-dumped on startup; fixed within two days.
- **0.2.25.0** (2020-05-04/11) - packages for all architectures published; upgrades no
  longer require uninstalling the previous version first.
- **0.2.24.7** (2020-04-17/20) - the original DSM package: `postinst`/`preuninst`/
  `postuninst` lifecycle scripts, dedicated package user, `config.xml`/
  `config-cast.xml` support, port-in-use check, Sonos latency defaults (`-l 1000:2000`).
