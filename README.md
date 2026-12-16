# PokeXGames Client — 15/12/2026 build

PokeXGames · OTClient-based PokeTibia · x64 + win32 + Linux · build 1797330607 (10.56 DatSpr format)

Inventory of the decrypted client tree, counted as stored: the SPR is split into 45 parts and the LuaJIT modules were decompiled to `.lua`.

## By type

| Ext | Files | Size | What it is |
|---|---:|---:|---|
| `.spr` | 45 | 985.4 MB | `things0.spr` … `things44.spr`, decrypted sprite archives (plain header + zlib RGBA), 294,571 records |
| `.ogg` | 950 | 958.4 MB | 392 music tracks (`assets/musics`) + 558 sound effects (`assets/sounds`) |
| `.png` | 6,470 | 575.9 MB | UI skins, icons, Pokémon/character art, maps, item images |
| `.exe` | 3 | 46.4 MB | `pxgme.exe` (x64 client), `win32/pxgme32.exe` (32-bit client), `unins000.exe` (Inno Setup uninstaller) |
| `.ttf` | 67 | 27.9 MB | TrueType fonts loaded via `.otfont` |
| (none) | 2 | 24.2 MB | `.lam` launcher manifest (8,805 path+sha1 entries) and `pxgme-linux` (ELF64 x86-64 client) |
| `.dll` | 6 | 22.3 MB | ANGLE (`libEGL`, `libGLESv2`) + `d3dcompiler_47`, x64 at root and 32-bit in `win32/` |
| `.dat` | 2 | 6.7 MB | `things.dat` object definitions (89,033 records: 70,301 items, 11,420 outfits, 6,524 effects, 788 missiles) + `unins000.dat` uninstall log |
| `.lua` | 356 | 5.7 MB | module scripts, decompiled from LuaJIT bytecode (347 in modules, 5 locales, 3 init, `things.lua`) |
| `.otui` | 298 | 1.5 MB | OTML widget trees — every window and widget in the UI (264 in modules, 34 in styles) |
| `.idx` | 1 | 1.2 MB | `things.idx`, sprite offset index for `things0.spr` … `things44.spr` |
| `.frag` | 154 | 151.1 KB | GLSL fragment-shader sources (`assets/shaders`) |
| `.otpe` | 19 | 24.6 KB | particle effect definitions (`assets/particles`) |
| `.otmod` | 115 | 21.6 KB | module descriptors (115 modules under `assets/modules/`) |
| `.otml` | 6 | 16.2 KB | OTML config trees (`programs.otml`, `cursors.otml`, `colorscheme*.otml`, `mydata/settings.otml`, …) |
| `.otfont` | 8 | 10.3 KB | font descriptors (family, styles, outline; point at the `.ttf` files) |
| `.log` | 1 | 6.1 KB | `mydata/logs/clientlog-2147483647.log`, client log |
| `.md` | 1 | 1.6 KB | `assets/modules/uikit/post.md` (markdown demo text for the UI) |
| `.otmm` | 1 | 485 B | `mydata/minimap.otmm` (OTClient minimap) |
| `.rev` | 1 | 10 B | `assets/appbuild.rev` — build id `1797330607` |
| **Total** | **8,506** | **2,655.9 MB** | |

## By top level

| Path | Files | Size |
|---|---:|---:|
| `assets/` | 8,491 | 2,561.9 MB |
| executables (root) | 2 | 43.9 MB |
| `win32/` | 4 | 33.2 MB |
| dlls (root) | 3 | 11.5 MB |
| uninstaller (root) | 2 | 4.3 MB |
| `.lam` (root) | 1 | 1.1 MB |
| `mydata/` | 3 | 10.9 KB |
| **Total** | **8,506** | **2,655.9 MB** |

## Inside `assets/`

| Path | Files | Size | What it is |
|---|---:|---:|---|
| `assets/things/` | 48 | 992.3 MB | 45 `.spr` + `things.dat` + `things.idx` + `things.lua` |
| `assets/musics/` | 392 | 875.1 MB | music tracks (`.ogg`) |
| `assets/modules/` | 2,514 | 335.6 MB | 115 modules: `.lua` scripts, `.otui` trees, `.otmod` descriptors, images, sounds |
| `assets/images/` | 4,272 | 239.8 MB | game art: Pokémon, portraits, avatars, icons, maps, backgrounds, skins |
| `assets/sounds/` | 558 | 83.3 MB | sound effects (`.ogg`) |
| `assets/fonts/` | 75 | 27.9 MB | 67 `.ttf` + 8 `.otfont` |
| `assets/images_ui/` | 387 | 5.7 MB | UI icons and skins (`.png`) |
| `assets/locales/` | 5 | 1.6 MB | `context`, `en-us`, `es-419`, `pl-pl`, `pt-br` (`.lua`) |
| `assets/particles/` | 42 | 279.5 KB | 19 `.otpe` + 23 `.png` |
| `assets/shaders/` | 154 | 151.1 KB | GLSL `.frag` sources |
| `assets/styles/` | 35 | 122.6 KB | 34 `.otui` + 1 `.otml` (theme) |
| `assets/` (root files) | 7 | 62.2 KB | `init.lua`, `initlib.lua`, `init-repair.lua`, `programs.otml`, `appbuild.rev`, `appicon.png`, `pxgmeclient.png` |
| `assets/cursors/` | 2 | 329 B | `cursors.otml` + `targetcursor.png` |

## Notes

The SPR is rebuilt by concatenating `things0.spr` … `things44.spr` in numeric order (0, 1, …, 9, 10, … 44 — alphabetical would put `things10` right after `things1` and shift 91% of the sprite ids): 294,571 records, 985,428,031 B. The Salsa20/8 layer and the header XOR were removed; the zlib payload is the native layout.

`things.dat` / `things.idx` are the decrypted `things.kdat` / `things.kidx`: 89,033 object records (70,301 items, 11,420 outfits, 6,524 effects, 788 missiles) and the sprite offset table. `things.dat` matches `build1512/assets/things/things.dat` byte for byte.

Lua is shipped as LuaJIT bytecode only (`init-repair` is plain text). All 356 scripts were decompiled to `.lua`; the `.klua32` 32-bit clones carried the same code and were dropped. 115 modules in `assets/modules/`, 105 with `.otui` trees.

`pxgme.exe` and `win32/pxgme32.exe` have no version resource; `unins000.exe` is Inno Setup 51.1052; `pxgme-linux` is ELF64 x86-64.
