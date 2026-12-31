<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Pimp My Dungeon</h1>

*Pimp My Dungeon* (2013) by Scott Cawthon is a strategy game for iPhone and Windows Phone: you
furnish a dungeon with monsters against the heroes. This plays it on a Linux PC, with the mouse, the
keyboard or a gamepad.

It runs a small Android machine (QEMU) that shows nothing but the game and is gone when you leave
the game. The game was made for the iPhone, and is converted for this. The machine has no internet
connection, so nothing is sent anywhere.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows and macOS](#windows-and-macos) ·
  [On a phone](#on-a-phone)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself. It is not in the git repository; the zip version of this project has it in the
folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Pimp My Dungeon.ipa`, the iPhone game | `8fb913940dcffbe622466df01f83765338dbb5758ca4721d79ea27b9a656b501` |
| `Pimp My Dungeon.apk` | made from it, see [From the iPhone to Android](#from-the-iphone-to-android) |

The second one is what gets installed. The zip has both.

Also a PC with virtualization turned on in its BIOS or UEFI (called SVM on AMD, VT-x on Intel),
about 2 GB of disk space, most of it for Android, and 2 GB of free memory. The processor draws the
pictures; the graphics card doesn't matter.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/pimp-my-dungeon -- install ~/Downloads/"Pimp My Dungeon.apk"
nix run github:KaleniG/pimp-my-dungeon
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.pimp-my-dungeon = {
  url = "github:KaleniG/pimp-my-dungeon";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.pimp-my-dungeon.nixosModules.default ];
programs.pimp-my-dungeon.enable = true;
```

or, with Home Manager:

```nix
imports = [ inputs.pimp-my-dungeon.homeManagerModules.default ];
programs.pimp-my-dungeon.enable = true;
```

Rebuild, then install the game itself once:

```sh
pimp-my-dungeon install ~/Downloads/"Pimp My Dungeon.apk"
```

After that, *Pimp My Dungeon* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.pimp-my-dungeon = {
  gameFolder = null;  # where the game and your progress go; e.g. "$HOME/Games/PimpMyDungeon"
                      # null: ~/.local/share/pimp-my-dungeon
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.pimp-my-dungeon`.

## Debian, Ubuntu, Mint

```sh
sudo apt install qemu-system-x86 qemu-system-gui zenity e2fsprogs curl libarchive-tools cpio gcc libc6-dev
sudo adduser "$USER" kvm    # then log out and back in
```

Then, in the folder with this README:

```sh
./pimp-my-dungeon install    # with the .apk file behind it, if it is not in Game or Downloads
./pimp-my-dungeon menu       # adds it to your app menu
./pimp-my-dungeon            # starts it
```

The first command also downloads Android-x86, a free Android for PCs (740 MB).

## Fedora

```sh
sudo dnf install qemu-kvm qemu-ui-gtk qemu-audio-pa zenity e2fsprogs curl bsdtar cpio gcc
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S qemu-desktop zenity e2fsprogs curl libarchive cpio gcc
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install QEMU for x86 with its GTK window, and `mkfs.ext4`, `curl`, `bsdtar`, `cpio` and `gcc`. With
`zenity`, the app menu entry can ask how to start. You need to be allowed to use `/dev/kvm`. Then
use the same three commands as for [Debian](#debian-ubuntu-mint).

## Windows and macOS

This isn't for these. Use an Android emulator such as [BlueStacks](https://www.bluestacks.com/) and
drop the `.apk` file into its window. Not tested here.

## On a phone

The game was made for iPhones with iOS 5 to 10. What this makes out of it may also run on an old
Android phone. Not tested here.

## Playing

The game is made for touching: click where you would put your finger.

| | Mouse | Keyboard | Gamepad |
| --- | --- | --- | --- |
| Touch the screen | Left button | Space or Enter, where the cursor is | A (the lowest button) |
| Move the cursor | Move | Arrow keys or W, A, S, D | Cross or left stick |
| Back, which leaves the game | | Escape | Start or B |
| Quit | | Ctrl + Q, or close the window | Hold Start and Select for a second |

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or run `pimp-my-dungeon play` or `pimp-my-dungeon window`. The picture
always has the shape of a phone's screen. The window has the same shape and keeps it when you change
its size; in full screen, black bars fill the rest.

The game opens in a second or two. Android itself needs about half a minute to start, so this is
done after each game for the next one, in the background and without a window; that takes 1 GB of
disk space. Only the first time, or after an update of the system, you have to wait for it. To do
without it, set `PIMPMYDUNGEON_QUICKSTART=0`; then you see Android start each time.

All commands:

```
pimp-my-dungeon                  start the game; asks whether to use full screen or a window
pimp-my-dungeon play             start it in full screen
pimp-my-dungeon window [SIZE]    start it in a window, 900x540 if you don't say how large
pimp-my-dungeon install [FILE]   set everything up from Pimp My Dungeon.apk
pimp-my-dungeon menu             add the game to the app menu (not needed on NixOS)
pimp-my-dungeon prepare          get the next start ready, for the quick start
pimp-my-dungeon status           show what is installed where
```

Your progress is in the file `android.img` in `~/.local/share/pimp-my-dungeon`; to keep it somewhere
else, set `PIMPMYDUNGEON_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove
everything, delete that folder and, if you used `menu`, also
`~/.local/share/applications/pimp-my-dungeon.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/pimp-my-dungeon.png`.

## How it works

### From the iPhone to Android

The game only exists for the iPhone, and there is no iPhone emulator that runs it. But it was made
with Clickteam's *Multimedia Fusion*, like all games by Scott Cawthon: the game itself is only a
file with data, and an engine plays it. There is such an engine in each of his Android games, too,
but only with the parts that the game needs. `ipa2apk.py` takes the data out of the iPhone game, the
engine out of an Android game, the parts that are missing there out of other ones, and puts all of
that together into an Android app:

```sh
python3 ipa2apk.py "Pimp My Dungeon.ipa" "Pimp My Dungeon.apk" \
  "Chipper and Sons Lumber Co..apk" \
  "Golden Galaxy.apk" \
  "Use Holy Water.apk" \
  "FNaF World.apk" \
  "Five Nights at Freddy's Pizzeria Simulator.apk"
```

This needs Python 3, `apktool` and `openssl`, and those Android games, which are not in the git
repository or the zip. The pictures, sounds and rules of the game stay as they are; only the way
they are stored changes a little.

### The Android machine

The machine is [Android-x86](https://www.android-x86.org/) 7.1. It starts from the original image,
which is never written to. `android/build.sh` adds a few small files to its initrd, the first thing
Linux loads: `hook.sh` and `init.btw.rc` hook the others into Android's own start, `run.sh` installs
the game the first time, and later starts it and turns the machine off when it is closed, and
`controls` (from `controls.c`) turns mouse, keyboard and gamepad into touches. The gamepad is read
outside of the machine by `gamepad.c`. `fix.c` is loaded into the game to work around a fault of
Android-x86's graphics library, which draws plain areas such as a sky in black. `window.c` is loaded
into QEMU to change a few things about its window.

All of this comes from [block-tank-wars](https://github.com/KaleniG/block-tank-wars), where it is
explained in more detail.

Tested in December 2026 on NixOS. The other systems and a real gamepad are not tested.

## If something doesn't work

- **"this needs /dev/kvm":** turn on virtualization in the BIOS or UEFI. If it is on, add yourself to
  the group `kvm` and log out and back in.
- **It isn't smooth:** start it with `PIMPMYDUNGEON_SIZE=900x540` in front, for a coarser picture, and close
  other programs that keep the processor busy.

## Licenses

- The script, the small programs, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including `icon.png`: © Scott Cawthon. This project has nothing to do with
  them. Please don't upload the game here or ask for it in the issues.
- Android-x86 is free software with parts by Google that aren't. It is not included; it is downloaded
  from the project's own page on SourceForge.

`./make-zip "Pimp My Dungeon.apk"` packs this project together with the game into a zip in `dist/`, or in the folder
you name behind it, for your own computers (needs `zip`).
