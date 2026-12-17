# Updating

You can always update by hand: download the new `Quntur-setup.exe` and run it (your settings, undo records and log are kept), or replace `Quntur-portable.exe` with the new one. The app can also do it for you, as described here.

The rules are short:

- **It only checks when the window is open.** The background task (`guardian.ps1`) never uses the network.
- **It never installs without a click.** A check only tells you a newer version exists.
- **It verifies before it runs anything.** The exes are not code-signed yet, so the SHA256 check against `SHA256SUMS.txt` is what protects you from a corrupted or swapped download.

## Where updates come from

| Source | What it checks |
|---|---|
| **GitHub** (default) | The latest published release of [`InkaNode/quntur`](https://github.com/InkaNode/quntur/releases). Drafts and pre-releases are ignored. |
| **A local file or folder** | A `Quntur-setup.exe` or `Quntur-portable.exe` you point to, or a folder that holds the exe of your edition. Useful on a machine without internet or inside a company. |

The choice is stored in the `update` section of `config.json`:

```json
"update": { "source": "github", "path": "", "auto": true, "last": "" }
```

| Key | Meaning |
|---|---|
| `source` | `github` or `local`. |
| `path` | For `local`: the exe or the folder. |
| `auto` | Check by itself when the window opens, at most once every 24 hours. `false` means only when you ask. |
| `last` | When the last automatic check ran (UTC). Written by Quntur. |

## What a release must contain

For each release, three files with these exact names:

- `Quntur-setup.exe`
- `Quntur-portable.exe`
- `SHA256SUMS.txt`: one line per exe in the usual `sha256sum` format, the hash, two spaces (or a space and `*`) and the file name:

```text
<64 hex characters>  Quntur-setup.exe
<64 hex characters>  Quntur-portable.exe
```

The release tag must be a plain version such as `v0.1.0` or `0.1.0`. See [Building](building.md) for how to produce these files.

## What happens when you update

1. **Check.** Quntur compares the release version with the one in the `VERSION` file of the app you are running. A version that is not strictly newer is "up to date".
2. **Download.** It fetches the exe for your edition and the `SHA256SUMS.txt` of the same release into a new temporary folder. It only follows links that start with `https://github.com/InkaNode/quntur/releases/download/` over https, and it refuses a file that is far larger than expected.
3. **Verify.** It computes the SHA256 of the exe and compares it with the entry for that file name in `SHA256SUMS.txt`. If the hash differs, or the file has no entry, it deletes the download and tells you. It checks again just before using the file.
4. **Apply, only after your click.**
   - *Installed edition:* it starts the new `Quntur-setup.exe`, which updates the files in `Program Files\Quntur`. Your settings and log are kept.
   - *Portable edition:* it replaces `Quntur-portable.exe` and restarts it. The previous exe is kept as `Quntur-portable.exe.old` until the next start, then deleted.

Running from a source checkout (no edition) is not updated this way: use `git pull`.

### Local updates

For a local source, Quntur reads the exe's product name (it must be `Quntur`) and version, and offers it only if it is newer than the running one. If a `SHA256SUMS.txt` sits next to the exe, the exe must match it. If there is none, there is nothing to compare against, so keep the sums file next to the exe whenever you can.

## SmartScreen

The exes are not code-signed yet, so Windows SmartScreen can warn about them when you download one in a browser. The updater's SHA256 check does not replace that warning for a file you download yourself; for that, use the check described in the [README](../README.md#check-the-download).
## If an update fails

The message in the window says which step failed: no connection, the release has no files for your edition, the hash does not match, or the local file is not a Quntur build. Nothing has been installed in any of those cases. Try again later, or update by hand from the [releases page](https://github.com/InkaNode/quntur/releases/latest) after checking the hash.
