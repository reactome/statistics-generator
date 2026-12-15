# Working in this repository

The statistics generator runs once per Reactome release. It reads the release's
graph and writes the per-species statistics, the species tree and the summary
that the website shows. The principles are in
[`.specify/memory/constitution.md`](.specify/memory/constitution.md); where this
file and the constitution disagree, the constitution wins.

## Use Spec Kit

Any change to what the generator publishes goes through Spec Kit before any
code. That covers a new or changed column, a new output file, a change to how
something is counted, or a change to the species tree. The specs live in
[`specs/`](specs/).

- **The sequence** is `/speckit-specify` → `/speckit-plan` → `/speckit-tasks`,
  then implementation task by task (`/speckit-implement`, or by hand).
- **Continuing work a spec already covers** means adding or ticking a task in
  that spec, not working off-spec. For example, the reaction counts and the tree
  are spec 001.
- **Keep `tasks.md` current.** The pull request that completes a task ticks it
  and adds its PR number, in the same pull request.
- **Record the reasons.** A spec says what each number counts in words, why each
  rule is there, and what it gave on a real release graph.
  [`specs/001-species-statistics-for-inference`](specs/001-species-statistics-for-inference/spec.md)
  is the example to follow.
- **A small fix** that changes no published file needs no spec.

## Before a pull request

- **Run the query against a release graph** and compare every existing column
  with main's query. They must not change, row order included.
- **Check the tree:** `Rscript tests/check_species_tree.R` (needs `ape`). See
  every new check fail on the thing it guards against before trusting it.
- **CI runs `lintr` with errors on.** A line naming data columns needs
  `# nolint[object_usage_linter]`, as the existing ones have.
- **`.github/workflows/ci.yml` uses CRLF line endings.** Keep them.
- **No comments in `cypher_queries/*.cyp`.** The R driver sends a query as one
  line, so a `//` comment ends the query there. CI refuses them.

## This repository is public

No host names beyond the public download site, no server paths, credentials,
internal release process or people's names: in code, comments, specs, commits
or pull requests.
