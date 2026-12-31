![image](https://github.com/mytechnotalent/FighterVex-L/blob/main/FighterVex.png?raw=true)

## FREE Reverse Engineering Self-Study Course [HERE](https://github.com/mytechnotalent/Reverse-Engineering-Tutorial)

<br>

# FighterVex

A classic shooter for up to 4 players with its own small engine in x64 NASM assembler. This is the version for Linux x64 (the Windows version lives in [FighterVex-W](https://github.com/mytechnotalent/FighterVex-W)).

Everything about a level is made in Ultimate Doom Builder. The engine loads WADs, draws, plays sound and music, reads the input, connects players over the network, and knows the standard rules of Doom. It holds nothing about any single level, so it plays **any** Doom II format WAD.

<br>

# Download and play

Do not want to build it? Grab the ready-to-play archive from the [Releases](https://github.com/mytechnotalent/FighterVex-L/releases) page. It already contains the engine and every WAD it needs.

1. Download `FighterVex-L-1.0.0.zip`.
2. Unzip it anywhere: `unzip FighterVex-L-1.0.0.zip`.
3. Run it: `cd FighterVex-L-1.0.0 && ./FighterVex`.

<br>

# Build

You need `nasm`, `gcc`, `ld`, `make` and the usual OpenGL/X11 development libraries. On Debian or Ubuntu:

```sh
sudo apt install nasm gcc make libgl1-mesa-dev libx11-dev \
     libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev
```

The finished raylib library is already in `lib`, so one command builds the game:

```sh
./build.sh
```

It makes the `FighterVex` binary. Only if you change raylib in `vendor`, or if `lib` is missing, build the library first:

```sh
./tools/build_raylib.sh
```

<br>

# WADs the engine needs

The engine itself ships no art. It loads three WADs, named in `game.cfg`:

| Role | File | Where to get it | License |
| --- | --- | --- | --- |
| `base` | `wads/freedoom2.wad` | [Freedoom: Phase 2](https://freedoom.github.io/download.html) | BSD style |
| `pack` | `wads/otex.wad` | [OTEX 1.1 by ukiro](https://doomshack.org/wads/otex.html) | free to share, **not for commercial use** |
| `wad` | `game.wad` (your level) | made in Ultimate Doom Builder | yours |

The two big WADs are not stored in git (see [`wads/README.md`](wads/README.md)); the Releases archive already has them. The included `game.wad` is a small example level.

<br>

# Configuration

`game.cfg` sits next to the binary and says which files the game uses. Every path starts at the folder of the game. Each line is `key = value` and `#` starts a comment.

```ini
title = FighterVex
base  = wads/freedoom2.wad
pack  = wads/otex.wad
wad   = game.wad
map   = MAP01
music = assets/music/alexgrohl-metal-dark-matter-111451.mp3
scale = 2
port  = 5029
```

| Setting | Meaning |
| --- | --- |
| `title` | Name shown on the window |
| `base` | WAD with weapons, enemies, sounds and colors, loaded first |
| `pack` | WAD with textures |
| `wad` | WAD of your game from Ultimate Doom Builder |
| `map` | First map, by its name in the editor (e.g. `MAP01`) |
| `music` | Music that repeats: a file (OGG, MP3, WAV, FLAC, QOA) or a lump in a WAD |
| `scale` | Scene pixels per monitor pixel per axis, 1 to 4 (2 on a 4K monitor renders at 8K) |
| `port` | UDP port for games with others; the host opens it on the router |

WADs load in the order `base`, `pack`, `wad`. If two WADs have a lump with the same name, the **later** one wins, so your WAD can replace any sound, texture or sprite.

<br>

# Use any WAD, step by step

FighterVex plays any Doom II (Doom format) WAD. There are two ways to load one.

### A. Try a WAD once, from the command line

The WAD you pass on the command line is loaded last, so it wins over the others:

```sh
./FighterVex my_level.wad
```

Add `+map` to jump straight to a map by its name:

```sh
./FighterVex my_level.wad +map MAP01
```

### B. Use a WAD every time

Edit two lines in `game.cfg` and just start the game:

```ini
wad = my_level.wad
map = MAP01
```

`map` must match the map name from the editor (`MAP01`, `MAP07`, ...).

### C. Make your own WAD in Ultimate Doom Builder

Ultimate Doom Builder runs on Windows (it works well under Wine or a Windows VM). The WAD it makes is cross-platform; copy it next to the Linux binary.

1. Start UDB. Press F6 (**Tools, Game Configurations**) and tick **Doom: Doom 2 (Doom format)**.
2. Open the **Resources** tab, **Add Resource**, **From WAD File**, and add `freedoom2.wad` (first), then `otex.wad` (second). Press OK.
3. Press Ctrl+N for a new map. Game configuration **Doom: Doom 2 (Doom format)**, level name `MAP01`.
4. Draw a room (Ctrl+D), set floor and ceiling (S), pick wall textures that start with `O` from OTEX (L).
5. Place a **Player 1 start** (thing 1) — without it the map will not start. Add a shotgun (2001), shells (2008), an imp (3001), and so on.
6. Save it next to the game as `my_level.wad`. **Do not overwrite `game.wad`.**
7. Load it with method A or B above.

### D. Put your own sounds or music in a WAD

- **Music:** drop a file in `assets/music` and point `music =` at it in `game.cfg`.
- **Sounds:** name each WAV/OGG by the Doom lump it replaces (`DSPISTOL`, `DSSHOTGN`, `DSPLASMA`, ...), then merge them into a copy of your WAD:

  ```sh
  python3 tools/add_to_wad.py my_level.wad my_sounds my_level_snd.wad
  ```

  The source WAD is only read; an existing output WAD is never overwritten.

<br>

# Run

```sh
./FighterVex                                  # the map named in game.cfg
./FighterVex +map MAP07                       # jump to a map by name
./FighterVex my_level.wad +map MAP01          # load a WAD and jump to its map
./FighterVex -shot /full/path/shot.png        # save one frame and quit
```

| Option | Meaning |
| --- | --- |
| `<file>.wad` | A WAD to load last (wins over the others) |
| `+map <name>` | Start on this map (by its editor name) |
| `-warp <number>` | Start on this map by its number |
| `-shot <path>` | Save frame 120 to a PNG and quit (ignores the mouse) |
| `-at <x> <y> <angle>` | Look from a given spot (handy with `-shot`) |
| `-host <addr:port>` | Host a network game |
| `-join <addr:port>` | Join a network game |

| Input | Action |
| --- | --- |
| W / S | Move forward / back |
| A / D | Strafe left / right |
| Mouse, &larr; / &rarr; | Turn and look |
| Left Ctrl, or left mouse | Fire |
| E or Space | Use doors, switches and lifts |
| 1 - 7 | Select a weapon |
| Left Shift | Walk (slow steps) |
| F1 | Toggle the info overlay |
| Esc | Menu |

<br>

# Network play for up to 4

One player hosts and opens the `port` from `game.cfg` (UDP) on the router. The others join the host's address:

```sh
./FighterVex -host 0.0.0.0:5029       # the host
./FighterVex -join 203.0.113.7:5029   # each other player
```

On one computer, use `127.0.0.1` for host and join while testing.

<br>

# Code layout

| Area | Purpose |
| --- | --- |
| `src/*.asm` | The engine in x64 NASM: WADs, renderer, things, weapons, map specials, HUD, menu, sound, network |
| `src/*.inc` | Shared constants, structures and raylib declarations |
| `src/platform.asm` | Everything only Linux has: window icon, full screen, UDP sockets |
| `vendor/raylib` | raylib source; `lib/libraylib.a` is the prebuilt static library |
| `tools/` | Python helpers: build raylib, merge WADs, check the code standard, format |
| `tests/` | Python and C tests that compare the engine against independent readers |
| `build.sh` | NASM assembles every file and gcc links it with raylib |
| `game.cfg` | The one file that points the engine at its WADs, map and music |

Every `.asm` file follows the project's strict standard: a header block, one job per function, a Doxygen-style block above each function, and a comment on every line, all checked by `python3 tools/check_standard.py`.

<br>

# Credits

The engine is by Kevin Thomas. See [`CREDITS.md`](CREDITS.md) for the WADs, textures, font, sounds, music and raylib, each with its license. OTEX and the bundled music may be shared for free but **not sold**.

<br>

# License

[MIT](https://github.com/mytechnotalent/FighterVex-L/blob/main/LICENSE)
