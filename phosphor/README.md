# Null File Phosphor

**A file manager that lives in your terminal. Move with WASD or the arrow keys, press Enter to open.**

![A video playing in Null File Phosphor](docs/video.png)

- **Pictures and videos** show in the box on the right as soon as you land on them. Videos play, without sound.
- **Text and code** show with line numbers. Press Tab to go into the file and scroll it. It's read only.
- **Compiled programs and other binary files** get a scrollable raw view.

| Pictures | Reading a file |
|---|---|
| ![A picture in the preview](docs/picture.png) | ![Reading a program file](docs/read.png) |

## Two types of Null File

Pick the one you like, the way you'd pick a desktop. Neither replaces the other, and you can install both.

| Type | What it is | Start it with |
|---|---|---|
| **[Null File Neon](https://github.com/Null0Grid/null-file#readme)** | Windows, mouse, tabs, thumbnails, graph view, encrypted Vault | `null-file` |
| **Null File Phosphor** (this one) | Text and keyboard. Works over SSH and on a machine with no desktop | `nf` |

## Install

Download from [Releases](https://github.com/Null0Grid/null-file/releases?q=phosphor) (the ones named Phosphor). One file covers every CPU.

| System | How |
|---|---|
| Debian, Ubuntu, Mint, Null OS | `sudo apt install ./null-file-phosphor_0.1.0_all.deb` |
| Fedora, openSUSE | `sudo dnf install ./null-file-phosphor-0.1.0-1.noarch.rpm` (openSUSE: `sudo zypper install ./…`) |
| Arch | put the attached `PKGBUILD` in an empty folder, then `makepkg -si` |
| Anything else | unpack the `.tar.gz`, then `./install.sh` (no root needed, installs to `~/.local`) |

It needs Python 3.9 or newer with `curses`. Pictures and video also need `ffmpeg`; everything else works without it. Linux only.
Check a download with `sha256sum -c SHA256SUMS --ignore-missing`.

### Stay in the folder you ended up in

Add this to `~/.zshrc` or `~/.bashrc`, and Q leaves your shell in the last folder:

```sh
eval "$(nf --shell-init)"
```

## Keys

| Key | Does |
|---|---|
| W S or Up Down | move the selection |
| Enter, D or Right | enter a folder, open a file |
| A, Left or Backspace | back up one folder |
| PgUp PgDn Home End | jump |
| Tab | read the preview: W S scroll, Tab or A goes back |
| J K | scroll the preview from the list |
| P | pictures and video on or off |
| `~` | go to your home folder |
| `/` | find in this folder |
| Space | select or unselect |
| C X V | copy, cut, paste |
| R, N | rename, new folder |
| Del | move to Trash (asks first) |
| `.` | show or hide hidden files |
| O | sort by name, size or date |
| Esc | clear find and selection, stop a copy |
| `?`, Q | help, quit |

## Good to know

- Text files open in `$VISUAL` or `$EDITOR`. Everything else opens in its normal app when a desktop is running.
- Pasting never overwrites: if the name is taken, you get `name (1)`.
- Del uses the same Trash as your desktop. There's no undo key yet.
- Pictures are sharpest in a terminal with full color, such as Konsole. Over a slow SSH link, press P to turn them off.
- No accounts, no telemetry, no network access.

## Build and test

```sh
cd phosphor
tests/keys.sh          # drives the real program with key presses (needs tmux)
packaging/build.sh     # makes every release file in dist/ (needs dpkg-deb and rpmbuild)
```

To release: update `VERSION` in `nf`, the file names above and `CHANGELOG.md`, then run **Actions → Phosphor release**. Its tags look like `phosphor-0.1.0` and are never marked "latest", because Null File Neon's updater follows the latest release.

## License

GPL-3.0-only, see [LICENSE](LICENSE). The Null name and mark belong to Null Labs: if you publish a changed version, give it another name.
