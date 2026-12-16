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

## Notes

The SPR is rebuilt by concatenating `things0.spr` … `things44.spr` in numeric order. The Salsa20/8 layer and the header XOR were removed, the zlib payload is the native layout.

Lua is shipped as LuaJIT bytecode only (`init-repair` is plain text). All 356 scripts were decompiled to `.lua`; the `.klua32` 32-bit clones carried the same code and were dropped.
