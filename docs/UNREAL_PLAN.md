# Unreal Engine plan

Epic SVTLW-106. Decisions are in `docs/DECISIONS.md` (Unreal Engine migration).

## Vision: what "AAA" means here

A small team cannot match studio content volume, so the bar is defined by what the player sees and feels:

- **Look:** a coherent dark-medieval art direction in 2.5D, real-time lighting (Lumen), fog, shadows, and a fortress that visibly grows through its upgrade stages.
- **Feel:** hit-stop, screen shake, impact VFX, animated defenders and enemies, readable hordes of 1000 on screen at a steady frame rate.
- **Sound:** layered music that rises with the wave, positional combat audio, UI sounds.
- **Polish:** controller support, accessibility options, a cinematic opening and ending, no placeholder blocks.
- **Performance:** 60 fps with 500 enemies on a mid-range PC, tracked in `docs/PERFORMANCE.md`.

## Engine mapping

| Godot | Unreal |
|---|---|
| GDScript systems | C++ module wrapping `core/`, Blueprints for content hooks |
| `.tres` resources (120) | Data Assets and Data Tables |
| Scenes | Levels and Blueprints |
| Control UI | UMG with Common UI |
| Particles | Niagara |
| Audio buses | MetaSounds and Sound Classes |
| Headless test scripts | `core/` C++ tests in CI, plus Unreal Automation tests |
| Save JSON | SaveGame wrapping the existing versioned format |

## Free and open asset sources

Only content under CC0, MIT, Apache-2.0 or CC-BY. Always confirm the licence on the asset's own page and record it in `assets/CREDITS.md`.

| Need | Sources to check |
|---|---|
| 3D models, kits | Quaternius, Kenney (both CC0), Poly Pizza (per-asset licence), Sketchfab (filter CC0 or CC-BY) |
| Textures, HDRIs | Poly Haven, ambientCG (both CC0) |
| Music | Kevin MacLeod / Incompetech (CC-BY), OpenGameArt (per-asset licence) |
| Sound effects | Freesound (CC0 only), Kenney audio (CC0) |
| Fonts | Google Fonts (OFL), Fontsource |
| Tools | Blender (modelling and animation), Audacity, Krita, all free and open source |

## Order of work

1. SVTLW-107 decisions (this document).
2. SVTLW-109 portable rules library `core/` with tests and CI.
3. SVTLW-108 Unreal project scaffold, wrapping `core/`.
4. SVTLW-110 gameplay, SVTLW-111 UI, SVTLW-112 art, SVTLW-113 VFX and audio.
5. SVTLW-114 parity and QA, SVTLW-115 Steam, SVTLW-116 retire Godot.
