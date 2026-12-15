# statistics-generator Constitution

The statistics generator runs once per Reactome release. It reads the release's
graph database and writes the per-species statistics, the species tree and the
summary that the website and the release announcement show. These principles
decide how it changes.

## Core Principles

### I. Every number is defined in words first

Each column the generator publishes has a definition in plain language: what is
counted, what is left out, and why. The definition lives in the feature's spec
under `specs/`, and the Cypher that computes it carries the same rule in a
comment. A reader of the website must be able to learn what a number means
without reading code.

### II. Measure on the graph, not by inference

A counting rule is checked against a real release graph before it is adopted.
The spec records the numbers it gave, for every species, and what each rule
excluded. Where a number surprises a curator, the answer is found in the graph
(which reactions, linked how), not argued from the code.

### III. Published files are an interface

`release_stats`, `ordered_release_stats.tsv`, `summary_stats.json`,
`species_tree.nwk` and the other files in a release's `stats/` folder are read
by the website and by people. New columns are added at the end. Existing
columns keep their names, order and meaning; a change of meaning is a new
column. Readers take columns by name.

### IV. Every check is seen failing

A test or CI check is trusted only after it has been seen to fail on the thing
it guards against: a broken tree, a wrong count, a lint. The pull request says
how it was seen failing.

### V. Scientific content is curators' to decide

How reactions are counted, and how species are related in the tree, are
decided with Reactome's curators and backed by sources. The spec records the
decision and its reasons. Tools and conventions do not settle them.

### VI. This repository is public

No host names beyond the public download site, server paths, credentials,
internal release process or people's names, in code, comments, specs, commits
or pull requests.

## Development Workflow

Work that changes what the generator publishes goes through Spec Kit:
`/speckit-specify` → `/speckit-plan` → `/speckit-tasks`, then implementation
task by task. The pull request that completes a task ticks it in `tasks.md`
with the pull request's number. A small fix that changes no published file
needs no spec.

## Governance

This constitution guides every change to the repository. Amending it is a pull
request that says what changes and why.

**Version**: 1.0.0 | **Ratified**: 2026-12-15 | **Last Amended**: 2026-12-15
