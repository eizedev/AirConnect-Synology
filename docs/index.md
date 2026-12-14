---
hide:
  - navigation
  - toc
---

<!-- markdownlint-disable MD013 MD033 MD041 -- the hero and cards markup of the shared eizedev design -->

<div class="hero" markdown>

<p class="hero-kicker">Synology DSM 7 · SRM · AirPlay</p>

# AirConnect for Synology

<p class="hero-lead">Synology package of <a href="https://github.com/philippe44/AirConnect">AirConnect</a> for DSM 7 and SRM: makes <strong>Sonos, UPnP/DLNA and Chromecast</strong> speakers appear as AirPlay targets, installed and updated from Package Center.</p>

[Install](installation.md){ .md-button .md-button--primary }
[Download](https://github.com/eizedev/AirConnect-Synology/releases/latest){ .md-button }

</div>

<div class="cards" markdown>

- [**Installation**](installation.md)<br>Which package you need, install, upgrade.
- [**Shared folder and logs**](shared-folder.md)<br>Edit the configuration from your PC, find the logs.
- [**Configuration**](configuration.md)<br>`airconnect.conf`, speaker filter, player tuning.
- [**Architectures**](architectures.md)<br>Every package, platform code and the DSM 5/6 line.
- [**Troubleshooting**](troubleshooting.md)<br>Install errors, missing players, multicast, debug logs.
- [**Development**](development/build.md)<br>Build the packages yourself, packaging conventions.

</div>

## What it does

[AirConnect](https://github.com/philippe44/AirConnect) by philippe44 is a bridge that lets
AirPlay stream to speakers that do not speak AirPlay themselves. This project packages it
for Synology NAS (DSM 7) and Synology Routers (SRM): install it, and your existing
speakers show up as AirPlay targets.

- One package for both **Sonos/UPnP** and **Chromecast** devices; you don't need to choose.
- Works out of the box with tuned defaults; most setups need no configuration.
- Runs as a dedicated low-privilege `airconnect` user on DSM 7, not as root.
- Fully managed by DSM: Package Center install, upgrade and uninstall wizards, no manual
  service setup.
- Optional: link `airconnect.conf`, the log and config files into a shared folder for SMB
  access without SSH (off by default).
- Automatic log rotation (50 MB cap, one backup kept).
- Fixed RTP/HTTP port range for firewall rules
  ([#142](https://github.com/eizedev/AirConnect-Synology/issues/142)).

## AirPlay or Spotify?

Want Spotify rather than AirPlay? [SpotConnect-Synology](https://github.com/eizedev/SpotConnect-Synology),
the sibling package, makes the same speakers appear in the Spotify app as real **Spotify
Connect** devices. With AirConnect your phone is a link in the audio chain: the music stops
when it leaves the Wi-Fi, and only Apple devices can send. With SpotConnect the NAS holds
the stream and your phone is only a remote, so Android works too and anyone in the house
can take over. The two run side by side: AirConnect still covers everything that is not
Spotify, plus Chromecast, which SpotConnect does not do.

## Credits

- [philippe44](https://github.com/philippe44) for [AirConnect](https://github.com/philippe44/AirConnect)
  itself. Its binaries are under their own
  [license](https://github.com/philippe44/AirConnect/blob/master/LICENSE); this packaging
  is [MIT](https://github.com/eizedev/AirConnect-Synology/blob/master/LICENSE).
- [@bandesz](https://github.com/bandesz) for the initial idea and work on a Synology
  package for AirConnect.
