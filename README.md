# PokeXGames Client — 18/12/2026 build

PokeXGames · OTClient-based PokeTibia · x64 + win32 + Linux · build 1797589805

Inventory of the decrypted client tree, counted as stored: the SPR is split into 45 parts and the LuaJIT modules were decompiled to `.lua`.

## By type

| Ext | Files | Size | What it is |
|---|---:|---:|---|
| `.spr` | 45 | 985.7 MB | sprite archives, `things0.spr` … `things44.spr` |
| `.ogg` | 966 | 975.2 MB | music and sound effects |
| `.png` | 6,522 | 593.7 MB | UI and game art |
| `.exe` | 3 | 46.4 MB | x64 client, 32-bit client, uninstaller |
| `.ttf` | 67 | 27.9 MB | fonts |
| (none) | 2 | 24.3 MB | `.lam` manifest and `pxgme-linux` |
| `.dll` | 6 | 22.3 MB | ANGLE and d3dcompiler_47 |
| `.dat` | 2 | 6.7 MB | `things.dat` object definitions and `unins000.dat` |
| `.lua` | 356 | 5.7 MB | decompiled Lua scripts |
| `.otui` | 298 | 1.5 MB | UI widget trees |
| `.idx` | 1 | 1.2 MB | `things.idx` sprite index |
| `.frag` | 154 | 151.1 KB | GLSL shaders |
| `.otpe` | 19 | 24.6 KB | particle effects |
| `.otmod` | 115 | 21.6 KB | module descriptors |
| `.otml` | 6 | 16.2 KB | config trees |
| `.otfont` | 8 | 10.3 KB | font descriptors |
| `.log` | 1 | 6.1 KB | client log |
| `.md` | 1 | 1.6 KB | markdown demo text |
| `.otmm` | 1 | 485 B | minimap |
| `.rev` | 1 | 10 B | build id `1797589805` |
| **Total** | **8,574** | **2,690.8 MB** | |

## By top level

| Path | Files | Size |
|---|---:|---:|
| `assets/` | 8,559 | 2,596.8 MB |
| executables (root) | 2 | 43.9 MB |
| `win32/` | 4 | 33.2 MB |
| dlls (root) | 3 | 11.5 MB |
| uninstaller (root) | 2 | 4.3 MB |
| `.lam` (root) | 1 | 1.2 MB |
| `mydata/` | 3 | 10.9 KB |
| **Total** | **8,574** | **2,690.8 MB** |

## Notes

The SPR is rebuilt by concatenating `things0.spr` … `things44.spr` in numeric order. The Salsa20/8 layer and the header XOR were removed, the zlib payload is the native layout.

Lua is shipped as LuaJIT bytecode only (`init-repair` is plain text). All 356 scripts were decompiled to `.lua`; the `.klua32` 32-bit clones carried the same code and were dropped.
