# Environmental non-random quizzes, story intrigue, actor proportions & foreground plate splicing — 14 December 2026

## Scope and changes made

1. **Environmental, non-random quiz system (`packages/shared/src/index.ts`, `apps/api/src/content.ts`, `apps/api/src/game.ts`, `apps/api/src/db.ts`, `apps/web/src/admin.tsx`, `client-godot/scripts/Main.gd`, `scripts/tests/plan04-ui-render.gd`, `scripts/fixtures/ui-fragments.json`)**:
   - Replaced `"Matematika"` subject with `"Sejarah"` (Nusantara coastal & maritime environmental history) across the shared `Subject` union, Zod catalog schema, admin dropdown, Godot biota labels (`"Keong Prasasti"`), and fixtures.
   - Kept internal `fragmentId: "rasio"` for backward compatibility with existing player inventories/icons, renamed its display title to `"Prasasti Pesisir"`, replaced all 15 math rows with 15 environmental-history questions (Sasi Laut/Awig-Awig, mangrove buffers, traditional charcoal/ijuk water filtration, stilt-house tidal architecture, coastal drainage, coral-lime chemistry heritage, and Prasasti Smara Kuno lore), and updated the 3 `"rasio"` Kedai recipes (`takaran`, `pompa`, `logistik`).
   - Added an idempotent migration in `apps/api/src/db.ts` (`seed()`) to upgrade an existing published `"Palung Smara · Fase 1"` catalog from `"Matematika"` to `"Sejarah"` without resetting accounts or custom non-math recipes.
   - Replaced random quiz selection in `apps/api/src/game.ts` (`POST /api/dive/challenge`) with deterministic lesson-linked selection:
     - Normal dives progress sequentially from the player's current day tier (`01..05` Day 1, `06..10` Day 2, `11..15` Day 3) and discovery count.
     - Gajah Mina boss targets map deterministically to the Phase 1 environmental culmination: targets 0–2 (`netralisasi_11..13`, acid-base neutralization chemistry) and targets 3–5 (`klorofil_11` Biologi, `ekosistem_11` Lingkungan, `rasio_11` Sejarah).

2. **Engaging story flow & reference pixel elements (`PhaseOneCutscenes.gd`, `PhaseOneStory.gd`, `CinematicActionLayer.gd`)**:
   - Tightened curiosity hooks across `prologue`, `first_dive`, `saras_visit`, `earthquake`, and chapter summaries (`PhaseOneStory.gd`) so every village/forest/sea observation foreshadows the environmental challenges and Gajah Mina's 6 seals, while preserving all `phase-one-cutscenes.gd` (`<=180` chars/beat) and `phase-one-dialogue-fidelity.gd` assertions.
   - Added reference-aligned floating diegetic discovery cards (`_draw_discovery_card`, crisp `BODY_FONT` header) on `prologue:10` (`JALA KOGNISI`), `saras_visit:2` (`PRASASTI SMARA`), and `garden_crisis:5` (`LAMUN WRINGIN`).

3. **Proportional cutscene actors & foreground plate splicing (`CinematicActionLayer.gd`)**:
   - Harmonized oversized cutscene actors (`saras_visit:2` `3.90 -> 2.72`, `garden_crisis:5` `3.55 -> 2.68`, `garden_crisis:4:lurah` & `earthquake:1:lurah` `3.25/3.20 -> 3.00`) while staying within all `phase-one-hero-staging.gd` ink-height bounds.
   - Added `_draw_plate_slice()` aligned to `_backdrop_rect()` and spliced foreground plate geometry over actors/boats in `griya-arrival-dock.png` (mooring bollard + left rocks), `kedai-interior.png` (counter fascia), `garden-crisis.png` (bottom raft rim + crate), `balai-quake.png` (corner tables/plants), and `griya-map-room.png` (foreground chest/crates).

## Local verification

- `npm run typecheck`: passed.
- `npm run check:world` (Godot 4.7.2 headless): **110/110** scripts + procedural creatures + 10-species/722-frame swim atlas passed with zero `SCRIPT ERROR` / `ERROR:`.
- After final `BODY_FONT` discovery card refinement: `phase-one-hero-staging.gd` (`CINEMATIC_CAPTURE=1` on `saras_visit:2`, 128 checks + 128 native Metal captures), `phase-one-shot-motion.gd`, `phase-one-cutscenes.gd`, and `npm run build` passed with zero errors; `saras_visit-02-saras-t2-667x375.png` visually inspected.
