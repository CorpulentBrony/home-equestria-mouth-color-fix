# Mouth Color Fix

A lightweight mod for [**Home: Equestria**](https://github.com/homedevanon/home-equestria) by **TwifagAnon** that recolors pony tongues and inner mouths to match show mouth colors.

![In-game preview on Twilight Sparkle](preview.jpg)

## What it changes

- **Tongue:** `#EF6F2F` (with automatic per-pony cel shadow shading)
- **Inner Mouth:** `#BB1C76` (with automatic per-pony cel shadow shading)
- **Teeth:** untouched
- **Zecora:** untouched

Works across Mane 6, background mares/stallions/fillies, Celestia & Luna, player AnonPony, and custom mod ponies built on `hybrid_mare.gd`.

Because this mod is a pure entry script (`Mods.on_node`) that replaces no game files:
- It won't conflict with other mods or be held back across game updates.
- You can toggle it **On/Off** live in **Settings → Mods** without restarting.

## Installation

1. Download `mouth_color_fix.pck` from the [**Releases**](../../releases) page.
2. Drop `mouth_color_fix.pck` into your Home: Equestria mods folder (or open **Settings → Mods → Open mods folder** in-game):
   - **Windows:** `%APPDATA%\home-equestria-public\mods\`
   - **Linux:** `~/.local/share/home-equestria-public/mods/`
   - **Quest:** `Android/data/org.homeequestria.game/files/mods/`
3. Restart the game and verify **Mouth Color Fix** is enabled under **Settings → Mods**.

## Building from source

Copy the `mods/mouth_color_fix/` folder into a [Home: Equestria](https://github.com/homedevanon/home-equestria) Godot 4.5 project root and run:

```bash
godot --headless --xr-mode off --path <project> --script res://tools/modding/build_mod.gd -- mouth_color_fix
```

To customize the colors, edit `TONGUE_COLOR` and `INNER_MOUTH_COLOR` at the top of `mods/mouth_color_fix/main.gd` before rebuilding.

## License

Released into the public domain under the [Unlicense](LICENSE).

AI disclosure: see [AI_DISCLOSURE.md](./AI_DISCLOSURE.md).
