# Installation

Before you start: AirConnect needs DSM 7.0-40000 or later on a NAS, or SRM 1.3 or later on a
Synology Router ([older DSM 5/6 devices](architectures.md#older-dsm-56-devices) have a
separate package line). Your speakers must be on the same network as the Synology device,
and that network must pass multicast (see
[Multicast and IGMP](troubleshooting.md#multicast-and-igmp-snoopingproxy)).

## Which package do I need?

Almost everyone wants the **DSM 7** line:

1. Check your device's CPU architecture on Synology's
   [What kind of CPU does my Synology NAS have?](https://www.synology.com/en-us/knowledgebase/DSM/tutorial/Compatibility_Peripherals/What_kind_of_CPU_does_my_NAS_have)
   page (or just try the `x86_64` package first if you're on any recent Intel/AMD-based
   NAS - it's by far the most common).
2. Download the matching `AirConnect-dsm7-<architecture>-<version>.spk` from the
   [latest release](https://github.com/eizedev/AirConnect-Synology/releases/latest).
3. Install it via Package Center (see [Install via Package Center](#install-via-package-center) below).

That's it for most people - the defaults just work, no configuration needed.

**Running a Synology Router (SRM), not a NAS?** Use the `srm-arm` package (RT6600ax:
`srm-aarch64`), SRM 1.3 or later - confirmed working on a real RT2600ac.

**Full architecture matrix, static-package fallback, and the older DSM 5/6 line:** see
[Architectures](architectures.md).

> **On very old hardware**, AirConnect can fail immediately with `FATAL: kernel too old` -
> a real, developer-confirmed issue, but **not predictable from your device model
> alone** (it depends on your current DSM patch level, not just kernel/platform). See
> [Troubleshooting](troubleshooting.md#fatal-kernel-too-old-crashes-immediately-on-old-hardware)
> before assuming your device isn't supported.

## Install from a package source

AirConnect is also listed in
[007revad's Synology Package Source](https://github.com/007revad/Synology_package_source).
Add it once in Package Center (`Settings` → `Package Sources` → `Add` → Name `007revad`,
Location `https://spkrepo.007daver.workers.dev/`), then install and update AirConnect from
the **Community** tab like any other Synology package - no manual downloads needed. See
[discussion #189](https://github.com/eizedev/AirConnect-Synology/discussions/189).

## Install via Package Center

<!-- prettier-ignore-start -->
<!-- Python-Markdown needs four spaces to keep an image inside a list item -->
1. Download your package (see [Which package do I need?](#which-package-do-i-need)).
2. Open **Package Center** on your Synology device.
3. Click **Manual Install** and upload the `.spk` file you downloaded.
4. Select which binaries to install (both, or just one if you only need Sonos/UPnP _or_
   Chromecast):

    ![AirConnect installation - selection step](assets/installation_selection.png)

5. Confirm the IP and port for `airupnp` (defaults to your device's primary IP - double
   check this if your device has a VPN, mesh, or other non-LAN default route):

    ![AirConnect installation - connection step](assets/installation_connection.png)

6. Optional - leave unchecked unless you specifically want to edit
   `airconnect.conf`/config files or view the log from your computer without SSH (see
   [Editing files from your PC](shared-folder.md#editing-files-from-your-pc)):

    ![AirConnect installation - shared folder step](assets/shared_folder_wizard.png)

7. Finish the wizard. AirConnect starts automatically; your Sonos/UPnP and Chromecast
   devices should appear as AirPlay targets within a few seconds.

<!-- prettier-ignore-end -->

> **DSM 5/6:** see [Architectures](architectures.md#older-dsm-56-devices) -
> different (frozen) package line, same Manual Install steps.

## Verify your download

Optional. Every [release](https://github.com/eizedev/AirConnect-Synology/releases)
includes a `SHA256SUMS` file alongside the `.spk` packages, covering every architecture.
You'll only have the one you downloaded, so check just that line rather than the whole
file (which would otherwise report the other architectures as missing):

```sh
grep <your-file>.spk SHA256SUMS | sha256sum -c -
```

On macOS:

```sh
grep <your-file>.spk SHA256SUMS | shasum -a 256 -c -
```

It should print `OK`. Most people don't need this; it's here for anyone who wants to
confirm a download wasn't corrupted or tampered with in transit.

## Upgrading

Install the new package over the old one via Package Center - your `airconnect.conf`
is preserved automatically. If you're moving from DSM 6 to DSM 7, download the
`dsm7-`-prefixed package for your architecture instead of the old one (the old package
won't run under DSM 7).

If install or upgrade fails outright, see
[Troubleshooting](troubleshooting.md#package-wont-install-update-or-start).

## Uninstalling

Uninstall from Package Center. Before the package directory is removed,
`airconnect.conf` and the log are copied into the `airconnect` shared folder as a
backup, unless you check **"Delete the contents..."** in the uninstall dialog. See
[Shared folder and logs](shared-folder.md#the-airconnect-shared-folder).

![AirConnect uninstall - optional cleanup step](assets/uninstall_wizard.png)
