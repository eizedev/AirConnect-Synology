# Shared folder and logs

## Editing files from your PC

By default, nothing is exposed outside the package directory - edit `airconnect.conf` or
place a custom `config.xml`/`config-cast.xml` directly via SSH
(`/volume1/@appstore/AirConnect/`, adjust `/volume1` for your install volume).

If you'd rather edit these from your computer without SSH, check **"Enable shared-folder
links"** during install or upgrade (off by default; upgrading shows the same option
again, preselected with your current choice, so you can change your mind later without
reinstalling). This links `airconnect.conf`, the log, and (if present)
`config.xml`/`config-cast.xml` into the package's `airconnect` shared folder.
Unchecking it again removes just those links - never deletes the real files. See
[step 6 of the installation](installation.md#install-via-package-center) for what this
looks like during install.

**Works over SMB only** - map the shared folder from Windows, Mac, or Linux (for example
`smb://<your-nas>/airconnect`); confirmed working, including editing and saving
`airconnect.conf` directly. **Not supported via File Station** (can't display symlinks
at all) **or AFP** (no equivalent setting). You'll also need to enable `allow symlinks`
under `Control Panel` → `File Services` → `SMB` → `Advanced Settings` on your Synology
device (a device-wide setting, not specific to this package) - activate both options
shown here:

![Enable symlinks in SMB Advanced Settings](assets/smb_symlink.png)

## The airconnect shared folder

**The `airconnect` shared folder always exists**, whether or not you ever check this
option - Synology's own packaging framework creates it unconditionally and gives
packages no supported way to remove it again, even when nothing is linked into it.
This is deliberate on Synology's part (a package silently deleting a shared folder
could destroy real user data), not a bug here. If you don't want it around at all,
remove it yourself: `Control Panel` → `Shared Folder` → select `airconnect` →
`Delete`, or via SSH: `sudo synoshare --del TRUE airconnect`.

**On uninstall**, this shared folder also doubles as a backup location:
`airconnect.conf` and the log are always copied there first as real files (not
symlinks) before the package directory is removed - regardless of whether you ever
enabled shared-folder links - unless you check **"Delete the contents..."** in the
uninstall dialog, since there's no point backing up something about to be deleted.

## Logs

- **AirConnect log**: `/volume1/@appstore/AirConnect/log/airconnect.log` (adjust
  `/volume1` for your install volume). View via SSH
  (`sudo /usr/syno/bin/synopkg log AirConnect`, or `tail -100 <path>`), or over SMB at
  `/volume1/airconnect/<packagename-lowercase>.log` if shared-folder links are enabled
  (see [above](#editing-files-from-your-pc)). Auto-rotates at 50 MB, keeping one backup
  (`airconnect.1.log`, deleted on next start).
- **DSM package log**: `/var/log/packages/AirConnect.log` - install/upgrade/uninstall
  history, mainly useful for debugging the package itself rather than AirConnect's
  runtime behavior.
