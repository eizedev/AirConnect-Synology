# tests/

Automated checks for the AirConnect-Synology packaging pipeline. There was no
test coverage at all before this - CI only ran `shellcheck` and an `ls`. That
gap is exactly how issue #107 happened: a corrupted binary from a broken
unzip step shipped in a release and nobody noticed until users reported it.

| Script                 | What it catches                                                                                                                                                                        | Would have caught #107?                                                           |
| ---------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| `validate_elf.py`      | Corrupted/wrong-architecture binaries: ELF magic, machine type, static/dynamic, min-kernel note, glibc symbol versions                                                                 | Yes - a non-ELF file fails immediately                                            |
| `validate_spk.sh`      | Malformed `.spk` structure, missing/invalid `INFO` fields, unsubstituted `#VERSION#`-style placeholders, missing/non-executable payload binaries or lifecycle scripts, corrupted icons | Yes, at the package-structure level (validate_elf.py catches the binary itself)   |
| `start_binaries.sh`    | Programs that are valid files but die right after their start, or report another version than the package (x86_64 and x86 only)                                                        | Yes - a broken file does not start                                                |
| `info_changelog.sh`    | A "What's New" text that leaves out upstream versions the package skipped                                                                                                              | n/a - different failure mode (it catches an incomplete text)                      |
| `upgrade_state.sh`     | What an update does to an existing installation's settings, against a mocked `SYNOPKG_*` environment                                                                                   | n/a - different failure mode (it catches updates changing settings by themselves) |
| `start_stop_status.sh` | What `status`/`stop`/`start` report and do when the config is missing, one binary died, or a foreign process has the same name                                                         | n/a - different failure mode (it catches Package Center showing the wrong state)  |

## `start_binaries.sh`

Starts `airupnp` and `aircast` from the pinned upstream release without a config, waits
10 seconds, and checks that each is still running and reports the version from
`upstream.json`. A program that crashes at start would otherwise reach users, as in
[#106](https://github.com/eizedev/AirConnect-Synology/issues/106). CI does this in a job
of its own with a read-only token, because it runs programs this repository does not build.

An x86_64 runner can start the `x86_64`, `x86_64-static` and `x86-static` builds. Not
covered: the ARM, PowerPC and dynamic `x86` builds, the options `start-stop-status` passes,
and playback, which needs a speaker.

```sh
src/dsm7/fetch-upstream.sh
chmod +x src/dsm7/bin/*-linux-x86_64
VERSION=$(jq -r .version upstream.json)
sh tests/start_binaries.sh "$VERSION" src/dsm7/bin/airupnp-linux-x86_64 src/dsm7/bin/aircast-linux-x86_64
```

## `info_changelog.sh`

Runs `src/dsm7/info_changelog.sh` with prepared changelogs and checks which upstream
versions end up in the "What's New" text: every one since the last
different version a package bundled, each entry with its version, and only the bundled one when the previous version is unknown. Run it
with `sh tests/info_changelog.sh`.

## `start_stop_status.sh`

Runs `start-stop-status` against the states an installation can really be in, for both
the `dsm7` and the legacy `dsm` tree: healthy, one of two binaries dead, config missing
while the binaries run, config missing with nothing running, and processes with the same
names that belong to something else. Stand-in processes are small scripts named
`airupnp`/`aircast` in a throwaway package directory, so they match the path-based process
lookup exactly as the real binaries do. Checked: what `status` reports (0 running, 3
stopped, 150 broken), that `stop` works without a config, that `start` without a config
refuses with a message, and that `start` first stops a binary left over from a partial
crash.

Run it with `sh tests/start_stop_status.sh`, or for one tree with
`sh tests/start_stop_status.sh src/dsm7`. Each `stop` waits the script's own 10 seconds,
so a full run takes a little over a minute.

## `upgrade_state.sh`

Simulates an update of an installed package and checks what it does to that
installation's settings, for both the `dsm7` and the legacy `dsm` tree. It
prepares a throwaway installation, sets the `SYNOPKG_*` variables DSM sets,
then runs `preupgrade`, the upgrade wizard and `postupgrade` against it. In
between it empties the package directory, as DSM does when it swaps in the new
package, so a config `preupgrade` failed to save shows up as lost.

Covered: a config old enough not to carry the shared-folder setting while the
shared folder is in use (the state most existing installations are in - it must
stay on), the same without the shared folder, an explicit setting in either
direction, the user changing it in the wizard, and an installation with no
config at all, where the update must refuse and ask for a clean reinstall
rather than continue with invented settings. The same goes for a config that
cannot be saved or put back; those two cases work through file permissions and
are skipped when running as root.

Run it with `sh tests/upgrade_state.sh`, or for one tree with
`sh tests/upgrade_state.sh src/dsm7`. It needs nothing but a POSIX shell.

## validate_elf.py

Pure standard library, no dependencies - parses the ELF header, program
headers (`PT_INTERP`, `PT_NOTE`/`NT_GNU_ABI_TAG`), and `.gnu.version_r`
directly, matching what `readelf -d`/`readelf -n` would show, without
depending on `readelf` being present in the CI image.

```sh
python3 tests/validate_elf.py --arch x86_64 target/airupnp target/aircast
```

`--arch` must be one of the `ARCH=` values used by `src/dsm7/Makefile`
(`arm`, `arm-static`, `armv5`, `armv5-static`, `aarch64`, `aarch64-static`,
`x86`, `x86-static`, `x86_64`, `x86_64-static`, `powerpc`, `powerpc-static`).

Hard failures (non-zero exit): missing ELF magic, wrong machine type for the
requested architecture, static/dynamic mismatch, and - only where directly
confirmed by measurement, see the comment in the script - a float-ABI
mismatch on `arm`/`armv5`.

Everything else (minimum kernel version, glibc symbol versions referenced,
interpreter path) is reported but does not fail the run by itself, and is
**purely descriptive** - the point of measuring it here is to know what
we're shipping, not to predict compatibility. Real-world testing (see the
project's `synology-kernel-compat` memory) found that the ELF note's
declared minimum kernel does not reliably predict whether a binary runs on
a given device: the runtime check it used to trigger was removed from
glibc around 2022, and whether it still fires depends on the target
device's own patched glibc build, which varies by DSM patch level, not
just by platform/kernel. **Do not build a static pass/fail compatibility
matrix or an `arch=` exclusion list from this data alone** - the project's
actual compatibility approach is a runtime probe at install time
(`scripts/preinst` actually attempting to run the binary), because that is
the only thing that reflects the real, per-device, per-patch-level
situation.

Findings recorded from real measurements so far are tracked separately from
this repository, not in the code itself - this readme stays about what the
tooling does, not about specific version numbers, which go stale.

## validate_spk.sh

Pure POSIX `sh` (checked with `dash -n`; no bash-only features), no
dependencies beyond `tar`, `od`, `grep`, `sed` - all present on the CI image
already used for `shellcheck`. Extracts a `.spk` into a temp dir and checks:

- required top-level members present (`INFO`, `package.tgz`, `LICENSE`,
  `scripts/`, `conf/`, `WIZARD_UIFILES/`, both icon PNGs; `CHANGELOG`
  missing is a warning, not a hard fail, since a network hiccup fetching it
  from upstream shouldn't block a release the way a corrupted binary should)
- `INFO` has every mandatory field (`package`, `version`, `description`,
  `arch`, `maintainer`, `os_min_ver`, `changelog`) non-empty, and **no leftover
  `#VERSION#`/`#INFO_ARCH#`/`#INFO_FIRMWARE#` placeholders** - this is the
  check that would catch a silently-failed `sed` substitution in the
  Makefile, a realistic failure mode nothing previously tested for
- `package.tgz` extracts and contains `airupnp`/`aircast`, both executable
- every lifecycle script in `scripts/` is present, executable, and starts
  with a shebang line
- both `PACKAGE_ICON*.PNG` have a valid PNG magic number; dimension changes
  from the current 64x64/256x256 are flagged as a warning (not a fail -
  it's informational, we don't have a confirmed source for what Synology
  actually requires here, see `tests/validate_elf.py`'s comment style on
  not asserting unverified specs as fact)

```sh
sh tests/validate_spk.sh dist/AirConnect-dsm7-x86_64-*.spk
```

This check exists because it caught a real bug the first time it ran: every lifecycle
script under `src/dsm7/scripts/` was tracked in Git as mode `100644` (non-executable),
and the built `.spk` inherited that. DSM tolerates this (it invokes the scripts via an
interpreter rather than executing them directly), but SRM does not - it broke
installation outright on a real router. Fixed and verified end-to-end on real hardware
(DS415+/DS923+ on DSM, RT2600ac on SRM) - see `CHANGELOG.md`'s `1.11.3-20260916` entry.
