# AirConnect package for Synology NAS and Synology Router

<!-- === Badges: Release & distribution === -->

| Release                                                                                                                                                                   | Release Date                                                                                                                                                     | Downloads (total)                                                                                                                                            | Downloads (latest)                                                                                                                                                                     | Package Source                                                                                                                                               |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| [![GitHub release (latest by date)](https://img.shields.io/github/v/release/eizedev/AirConnect-Synology)](https://github.com/eizedev/AirConnect-Synology/releases/latest) | [![GitHub release date](https://img.shields.io/github/release-date/eizedev/AirConnect-Synology)](https://github.com/eizedev/AirConnect-Synology/releases/latest) | [![GitHub All Releases](https://img.shields.io/github/downloads/eizedev/AirConnect-Synology/total)](https://github.com/eizedev/AirConnect-Synology/releases) | [![GitHub Latest Release Downloads](https://img.shields.io/github/downloads/eizedev/AirConnect-Synology/latest/total)](https://github.com/eizedev/AirConnect-Synology/releases/latest) | [![Available via 007revad Package Source](https://img.shields.io/badge/Package%20Center-007revad-blue)](https://github.com/007revad/Synology_package_source) |

<!-- === Badges: Quality & community === -->

| License                                                                                        | Security Scan                                                                                                                                                                      | Lint                                                                                                                                                                                         | Issues                                                                                                                                          | Discussions                                                                                                                                                                |
| ---------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [![License](https://img.shields.io/github/license/eizedev/AirConnect-Synology.svg)](./LICENSE) | [![Semgrep](https://github.com/eizedev/AirConnect-Synology/actions/workflows/semgrep.yml/badge.svg)](https://github.com/eizedev/AirConnect-Synology/actions/workflows/semgrep.yml) | [![GitHub Super-Linter](https://github.com/eizedev/AirConnect-Synology/actions/workflows/linter.yml/badge.svg)](https://github.com/eizedev/AirConnect-Synology/actions/workflows/linter.yml) | [![GitHub issues](https://img.shields.io/github/issues-raw/eizedev/AirConnect-Synology)](https://github.com/eizedev/AirConnect-Synology/issues) | [![GitHub discussions](https://img.shields.io/badge/Discussions-Check%20latest%20community%20posts-lightgrey)](https://github.com/eizedev/AirConnect-Synology/discussions) |

![AirConnect-Synology Logo](docs/assets/header.png)

Synology package of [AirConnect](https://github.com/philippe44/AirConnect) for DSM 7 and SRM:
makes Sonos, UPnP/DLNA and Chromecast speakers appear as
[AirPlay](https://en.wikipedia.org/wiki/AirPlay) targets, installed and updated from
Package Center. One package covers both device families; you don't need to pick.

**[Documentation](https://airconnect-synology.eize.dev/)**: which package you need,
installation, configuration, troubleshooting.

Want Spotify rather than AirPlay? [SpotConnect-Synology](https://github.com/eizedev/SpotConnect-Synology),
the sibling package, makes the same speakers appear in the Spotify app as Spotify Connect
devices. The two run side by side:
[AirPlay or Spotify?](https://airconnect-synology.eize.dev/#airplay-or-spotify)

## Quick start

1. Download the `AirConnect-dsm7-<architecture>-<version>.spk` for your device from the
   [latest release](https://github.com/eizedev/AirConnect-Synology/releases/latest)
   (most recent Intel/AMD NAS: `x86_64`; Synology Router: `srm-arm` or `srm-aarch64`). See
   [Which package do I need?](https://airconnect-synology.eize.dev/installation/#which-package-do-i-need)
2. Open **Package Center**, click **Manual Install** and upload the `.spk` file.
3. Finish the wizard. Your Sonos/UPnP and Chromecast devices appear as AirPlay targets
   within a few seconds.

> **Also listed in [007revad's Synology Package Source](https://github.com/007revad/Synology_package_source):**
> add it once in Package Center, then install and update AirConnect from the **Community**
> tab. See [Install from a package source](https://airconnect-synology.eize.dev/installation/#install-from-a-package-source).

## License

- AirConnect (the upstream binaries): see its own
  [LICENSE](https://github.com/philippe44/AirConnect/blob/master/LICENSE).
- AirConnect-Synology (this packaging): [MIT](./LICENSE).

## Credits

- [philippe44](https://github.com/philippe44) for AirConnect itself.
- [@bandesz](https://github.com/bandesz) for the initial idea and work on a Synology
  package for AirConnect.
- Sibling project: [SpotConnect-Synology](https://github.com/eizedev/SpotConnect-Synology),
  the same packaging approach applied to Spotify Connect.
