# Implementation Plan: Inferred and curated reactions per species, and a correct species tree

**Branch**: `stats/inferred-curated` | **Date**: 2026-12-15 | **Spec**: [spec.md](spec.md)

## Summary

Add two columns to the per-species statistics, computed in the existing species
query, and replace the species tree with a hand-written, topology-only tree
checked in CI. The definitions and the reasons for each rule are in the spec.

## Technical Context

- **Language**: R 4.3 (tidyverse, ggtree, gt) and Cypher against the release's
  Neo4j graph; Docker image built from `rocker/tidyverse`.
- **Inputs**: the release graph; `species_tree.nwk` in the package.
- **Outputs**: `release_stats`, `ordered_release_stats.tsv` (and `.html`),
  `reaction_release_stats`, `summary_stats.json`, `species_tree.nwk`, synced to
  the release's `stats/` folder on the download site.
- **Testing**: `lintr` (CI), `tests/check_species_tree.R` (CI, its own job, on
  pull requests and pushes to main), the query run against a release graph.

## Constitution Check

- **I. Defined in words**: the spec's Definitions; the Cypher repeats each rule.
- **II. Measured on the graph**: the spec's table, release 98, every species,
  and the excluded reactions examined one by one for mouse.
- **III. Files are an interface**: columns added at the end; existing columns
  unchanged (old and new query compared on the same graph: identical, row order
  included); the bar plot selects the features it draws.
- **IV. Seen failing**: the tree check fails on the old tree, a wrong pairing
  and a three-way split; the lint step failed in CI before the `nolint` marker.
- **V. Curators decide**: the counting rules and the tree were agreed with
  curators on 15 December 2026.
- **VI. Public**: no hosts, paths, credentials or names.

## Design

### The query (`cypher_queries/species.cyp`)

After the species' reactions are matched, an `OPTIONAL MATCH` on outgoing
`inferredTo` marks each reaction that is the source of an inference. A second
`WITH` aggregates per species: `COUNT(rle)` (unchanged `REACTIONS`), the
inferred sum, and the curated sum with its four conditions. The later pathway
and complex stages carry the two new counts through, and `RETURN` adds them as
the last two columns. Grouping per reaction before aggregating keeps the counts
from multiplying: one reaction with several `inferredTo` targets is still one
row.

The query file carries no comments: the R driver sends each query as one
line, so a `//` comment would swallow the rest of the query (the first release
99 run failed on exactly that). The reasons live in the spec; CI refuses `//`
in a query file.

### R (`statistics_functions.R`)

The gt table labels the two columns. The bar plot selects `SPECIES` and the
five features before `pivot_longer`; without that, every numeric column would
become a feature.

### The tree (`species_tree.nwk`, `tests/check_species_tree.R`)

One line of Newick with branching order only. The check uses `ape`: the 15
species exactly, rooted, binary, and 13 groups each monophyletic (Murinae,
Euarchontoglires, Cetartiodactyla, Laurasiatheria, Mammalia, Amniota,
Tetrapoda, Vertebrata, Ecdysozoa, Metazoa, Fungi, Opisthokonta, Amorphea). On
a rooted tree, Amorphea being one group means *Plasmodium* is the outgroup.
ggtree draws with `branch.length = "none"` and `ladderize = TRUE`, as before;
the website turns each split so that human comes first.

## Alternatives considered

- **Counting curated as `REACTIONS − INFERRED`**: includes reactions led by
  other species and the sources of inferences; mouse 1,599. Rejected (spec).
- **Fetching the tree from a service (TimeTree, Open Tree of Life) at each
  release**: an outside dependency at release time for a list that rarely
  changes, and TimeTree's tree is the one that was wrong. Rejected.
- **Computing the eligible count from the graph**: the graph does not record
  failed inferences. Rejected; the inference report is the source.
