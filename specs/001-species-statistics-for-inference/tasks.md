# Tasks: Inferred and curated reactions per species, and a correct species tree

**Input**: [spec.md](spec.md), [plan.md](plan.md)

## Phase 1: Setup

- [x] T001 Add Spec Kit to the repository (`.specify/`, `.claude/skills/`) and
      the constitution (`.specify/memory/constitution.md`). (#34)

## Phase 2: User Story 1 — inferred and curated reactions (P1)

- [x] T002 [US1] Add `INFERRED_REACTIONS` and `CURATED_REACTIONS` to
      `reactome-stats-package/cypher_queries/species.cyp` by the spec's
      definitions; compare the existing columns with main's query on a release
      graph (identical). (#34)
- [x] T003 [US1] Label the new columns in the gt table and keep the bar plot to
      its five features in `reactome-stats-package/statistics_functions.R`. (#34)
- [ ] T004 [US1] Re-run the generator for release 99 once this is merged, so
      that `99/stats/` has the new columns.
- [ ] T005 [US1] Decide which release step publishes `report_ortho_inference.txt`
      to the release's `stats/` folder from release 100 on: the orthoinference
      step itself, or this generator copying the archived report. Release 99's
      was uploaded by hand.

## Phase 3: User Story 2 — the species tree (P1)

- [x] T006 [US2] Replace `reactome-stats-package/species_tree.nwk` with the
      hand-written, topology-only tree; document its sources in `README.md`. (#34)
- [x] T007 [US2] Add `tests/check_species_tree.R` (15 species, rooted, binary,
      13 groups) and run it in its own CI job, lint it in the lint job; seen
      failing on the old tree, a wrong pairing and a three-way split. (#34)

## Dependencies

T002 → T004. T005 is independent of the code here. The website's page reads
the new columns and the report when both are present, and shows the old view
until then.
