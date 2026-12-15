# Feature Specification: Inferred and curated reactions per species, and a correct species tree

**Feature Branch**: `stats/inferred-curated`
**Created**: 2026-12-15
**Status**: Implemented (#34)

## Why

The website's *Computationally inferred events* page shows, for each species,
how much of human biology Reactome has inferred for it. Reviewing the page,
Reactome's curators found three problems:

1. **The percentages had the wrong denominator.** The page divided each
   species' reactions by the human total (16,649 in release 99). The right
   denominator is the number of human reactions *eligible* for inference
   (11,170 in release 99): a disease reaction, for example, is never inferred,
   so counting it made every species look less covered than it is.
2. **Inferred and curated reactions were one number.** A species' reaction
   count mixes reactions inferred from human with reactions curators entered
   for that species. Divided by the eligible count, mouse came out at about 95%,
   which a curator rightly doubted.
3. **The tree was wrong.** The species tree beside the chart paired
   *Dictyostelium discoideum* with *Plasmodium falciparum*. They are not
   sisters: *Dictyostelium* is an amoebozoan, which groups with animals and
   fungi (Amorphea), and *Plasmodium* (Alveolata, in SAR) is the outgroup to all
   of them.

## User Scenarios

### US1: A reader sees how many reactions were inferred and how many curated (P1)

A reader of the inferred-events page sees, for each species, the reactions
inferred from human and the reactions curated in that species, as two separate
numbers, and the inferred share of the eligible human reactions.

**Acceptance**: the release's `ordered_release_stats.tsv` has
`INFERRED_REACTIONS` and `CURATED_REACTIONS` per species, defined as below; the
existing columns are unchanged.

### US2: The tree beside the chart shows how the species are related (P1)

**Acceptance**: `species_tree.nwk` places *Dictyostelium* with the animals and
fungi and *Plasmodium* as the outgroup; a CI check fails on a tree that breaks
an agreed group.

## Definitions (the numbers, in words)

- **`INFERRED_REACTIONS`**: the species' reactions with `isInferred` true,
  that is, reactions orthoinference created from a human reaction. Every
  inferred reaction has a single species, so no further rule is needed.
- **`CURATED_REACTIONS`**: the species' **own** reactions (the reaction's
  species is this one) that are:
  - **not inferred**;
  - **not chimeric** (`isChimeric`: molecules from more than one species), so
    no one species can claim them;
  - for a species other than human, **not the source of an inference** (no
    outgoing `inferredTo`). A reaction curated in mouse so that a human reaction
    could be inferred from it is evidence for human biology, and is counted
    under human. Human's own reactions are the sources of every inference, so
    the rule does not apply to human.
- **`REACTIONS`** is unchanged: every reaction that lists the species. So
  `INFERRED + CURATED` can be less than `REACTIONS`.

## Decisions and reasons

### Why split the count at all

A single number hides what the reader most wants to know: how much of a
species' biology came from human by inference, and how much was studied in that
species. Curators asked that the page show both, in the chart and in the table.

### Why "curated" excludes reactions led by another species

The first version counted every non-inferred reaction that lists the species.
For mouse that included 185 reactions led by another species, 160 of them
human: human reactions curated with a mouse protein. Curators did not want
human-annotated chimeric reactions counted as mouse curation. So a reaction
counts only for its own species.

### Why "curated" excludes the sources of inferences

With the own-species rule, mouse still had 1,414 curated reactions. Checked in
the graph, 1,407 of them were the sources from which human reactions were
inferred (`inferredTo` a human reaction): mouse experiments used as evidence
for human biology. Curators said a reaction used for inference should not count
for the non-human species. The first rule excluded only sources of *human*
reactions; that left 7 mouse reactions, which a curator asked about. Each was
checked: 5 were sources for *Drosophila* reactions, 1 for a chicken reaction,
and 1 was a chimeric mutant form, and none was in any pathway. So the rule is
"the source of **any** inference" and "not chimeric", which leaves 0 for every
mammal.

### Double counting: what was checked, and what cannot be

A curated mouse reaction and an inferred one could describe the same biology.
Orthoinference skips a human reaction that is already linked to a reaction in
the target species (`orthologousEvent` or `inferredFrom`), so linked curation
is not duplicated. On the release 98 graph no human reaction had both a curated
and an inferred mouse reaction, and no unlinked curated mouse reaction shared a
name with an inferred one. But curators noted that whether two reactions are
"the same" cannot be known in general. So the two counts are published
separately, and the website says they should not be added together as a
measure of coverage.

### Why the eligible count comes from the inference report, not the graph

The graph records the reactions that *were* inferred. It does not record the
human reactions that were eligible but failed (a species lacking a
corresponding protein, for example). Only orthoinference sees those, and it
writes them in its report: `hsap to mmus: 9021 out of 11170 eligible reactions
(80.76%)`. The report is published as `report_ortho_inference.txt` in the
release's `stats/` folder, and the website reads each species' eligible count
from its line. In release 99 every species had the same eligible count, 11,170.
For release 99 the report was uploaded once by hand, since orthoinference had
already run; which release step publishes it from now on is task T005.

### Why the tree is written by hand, with branching order only

The tree came from TimeTree, with divergence times. Its deepest split put
*Dictyostelium* with *Plasmodium*, which current eukaryote phylogeny does not
support (Burki et al. 2020, *Trends in Ecology & Evolution* 35:43–55; Adl et al.
2019, *Journal of Eukaryotic Microbiology* 66:4–119): Amoebozoa groups with the
opisthokonts in Amorphea, and SAR lies on the other side of the root. The chart
draws the tree without branch lengths, so the times added nothing but a source
of error. The species change rarely, so a hand-written tree that anyone can
review beats fetching one from an outside service at every release. The
vertebrate and invertebrate groupings follow NCBI Taxonomy.

`tests/check_species_tree.R` holds the tree to 13 groups every source agrees
on: from mouse with rat, and cow with pig, up to Amorphea. It also requires
every split to name exactly two branches. It fails on the old TimeTree tree
("Amorphea is not one group"), on a tree pairing dog with cow, and on a
three-way split.

### Why the existing columns and file layout stay as they are

The website and people read these files. New columns go at the end, and the
bar plot selects the five features it draws so the new columns do not appear
in it as unnamed bars.

## Measured on the release 98 graph

| Species | REACTIONS | INFERRED | CURATED |
| --- | ---: | ---: | ---: |
| Homo sapiens | 16,503 | 2,477 | 13,710 |
| Mus musculus | 10,538 | 8,939 | 0 |
| Rattus norvegicus | 9,115 | 8,698 | 0 |
| Bos taurus | 8,668 | 8,572 | 0 |
| Sus scrofa | 8,231 | 8,222 | 0 |
| Canis familiaris | 8,014 | 8,002 | 0 |
| Gallus gallus | 7,408 | 7,201 | 153 |
| Danio rerio | 6,244 | 6,241 | 0 |
| Xenopus tropicalis | 5,687 | 5,685 | 0 |
| Drosophila melanogaster | 5,058 | 4,809 | 224 |
| Caenorhabditis elegans | 4,095 | 4,089 | 0 |
| Dictyostelium discoideum | 2,589 | 2,589 | 0 |
| Saccharomyces cerevisiae | 1,649 | 1,557 | 0 |
| Schizosaccharomyces pombe | 1,572 | 1,569 | 0 |
| Plasmodium falciparum | 970 | 970 | 0 |

Human's 2,477 inferred reactions were inferred from experiments in other
species. Human's curated count leaves out 237 chimeric reactions.

## Out of scope

- The website's page itself (the WebsiteAngular repository).
- Changing `REACTIONS`, which keeps its long-standing meaning.
