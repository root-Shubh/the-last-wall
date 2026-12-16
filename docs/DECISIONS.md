# Decisions

Each design or technical decision is recorded here: date, decision, reason, and alternatives rejected. Newest entries go at the bottom of their section.

## Process

### 2026-11-14: Branching strategy
- **Decision:** `master` is the golden source and receives releases only. `develop` is the integration branch. `qa`, `staging` and `release` are protected environment branches. Feature work uses `feature-SVTLW-<n>` from `develop`, merged by pull request.
- **Reason:** the team process agreed for sv_devtools, applied here so both projects follow the same rules.
- **Rejected:** `main` as default (kept `master` to match the team process); trunk-based development with no `develop` (promotion through environments needs a stable integration point).

### 2026-11-14: Commit and Jira convention
- **Decision:** commit subject `SVTLW-<n> #comment <summary>`, with the same summary posted as a Jira comment.
- **Reason:** Jira progress mirrors commits exactly.

### 2026-11-14: Repository visibility
- **Decision:** the repository is public. The licence text is owned and changed by the repository owner.
- **Reason:** branch protection rulesets require a paid plan on private repositories. The owner chose to make the repo public to enable them.
- **Rejected:** upgrading to a paid plan (not approved).

### 2026-11-14: Pull requests and merges
- **Decision:** every change goes through a pull request into `develop`. `master` changes only through release promotion. The owner may merge through the admin bypass in the ruleset.
- **Reason:** review trail for each ticket and protection against accidental force pushes.

## Engine and tooling

### 2026-11-14: Godot 4.7 with GDScript
- **Decision:** Godot 4.7.2 stable, GDScript, static typing everywhere.
- **Reason:** the brief specifies Godot 4.x and GDScript. Static typing catches errors at parse time and helps the performance target.
- **Rejected:** C# (not required, slower iteration in the editor for this scope).

### 2026-11-14: GL Compatibility renderer
- **Decision:** `gl_compatibility` for both desktop and mobile settings.
- **Reason:** Windows-first target with broad hardware support. The 2D game does not need the Forward+ features.
- **Rejected:** Forward+ (heavier, not needed for 2D).

### 2026-11-14: Base resolution 1280×720
- **Decision:** window 1280×720, stretch mode `canvas_items`, aspect `keep`.
- **Reason:** a readable battlefield with hundreds of enemies needs a fixed logical size.

## Design

### 2026-11-14: Character choice is cosmetic
- **Decision:** male and female avatars have identical gameplay.
- **Reason:** brief requirement, and it keeps balance work independent of the choice.

### 2026-11-14: Only physical damage in M1
- **Decision:** the combat pipeline supports damage types, but M1 uses physical only.
- **Reason:** elemental damage depends on the Arcane research branch, which is M3.

### 2026-11-14: Upgrades are data, not code
- **Decision:** upgrade definitions are Resources with base cost, cost multiplier, effect, maximum level and prerequisites.
- **Reason:** the balance simulator (M7) needs to read them without running game code.

## Technical

### 2026-11-14: Save writes are atomic
- **Decision:** write to a temporary file, then rename. Corrupt saves never overwrite a valid save.
- **Reason:** the brief forbids silent overwrite of valid saves.

### 2026-11-14: Fixed-step simulation tick
- **Decision:** combat and waves advance on a fixed tick, so pause and speed changes do not alter outcomes for a given seed.
- **Reason:** deterministic tests, and offline logic that does not depend on frame rate.

### 2026-11-14: Large numbers deferred to M4
- **Decision:** M1 uses plain numeric types. Mantissa and exponent representation comes with the instability work in M4.
- **Reason:** M1 values stay far below overflow, and the representation is only needed once progression reaches it.

## Unreal Engine migration (SVTLW-106)

### 2026-12-15: Rebuild in Unreal Engine 5 as 2.5D (SVTLW-107)
- **Decision:** the Unreal version keeps the side-on lane gameplay, but is rendered as 2.5D: 3D characters, enemies and fortress on a fixed side camera with slight perspective. Gameplay logic stays on a 2D lane.
- **Reason:** the lane layout keeps hordes readable and the simulation deterministic. 3D art gives the lighting, depth, VFX and animation that make a game look AAA, and openly licensed 3D asset kits are far more plentiful than 2D ones. Unreal's own 2D tools are weak.
- **Rejected:** staying 2D (no benefit from Unreal); full 3D camera control (breaks lane readability, large content cost); Paper2D (poor fit for AAA presentation).

### 2026-12-15: Free and open assets only
- **Decision:** every asset must be free to use commercially under CC0, MIT, Apache-2.0, or CC-BY (credit given). No licences with non-commercial, no-derivatives, or share-alike terms for game content. Every asset is recorded in `assets/CREDITS.md` with source and licence before it is committed.
- **Reason:** the game is intended for Steam, so commercial use must be clean.
- **Rejected:** paid marketplace packs (budget); assets whose licence cannot be verified; AI-generated art with unclear terms.

### 2026-12-15: Portable core, then Unreal on top
- **Decision:** game rules (BigNum, damage, economy, waves, save format) are ported first as a plain C++17 library in `core/`, with no Unreal dependency, tested by a normal C++ test runner and CI. The Unreal project wraps it in a module.
- **Reason:** Unreal cannot run in CI or in a headless sandbox, but plain C++ can. This keeps the rules verifiable, identical to the Godot behaviour, and reusable if the engine changes again.
- **Rejected:** writing all rules directly as Unreal classes (cannot be tested without the editor).

### 2026-12-15: Engine terms to check
- **Note:** Unreal Engine is free to download. Royalty and licence terms apply above a revenue threshold. Check Epic's current terms before release (SVTLW-115).

