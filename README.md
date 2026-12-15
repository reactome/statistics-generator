# Statistics Generator

## Cypher queries to generate automatically release statistics

Cypher queries are used to generate stats files. This file is used for the R script to generate image files for two Reaction web pages: [Statistics](https://reactome.org/about/statistics "Statistics") and [Computationally Inferred Events](https://reactome.org/documentation/inferred-events "Computationally Inferred Events")

## R script to generate image files

run.R is used to generate the plot for the release stats. To use this script, install R first. It is supposed to work with the latest version of R. But using **R 4.2** is recommended to avoid any incompatibility headache with used libraries. 

To run this script, the tree file, species_tree.nwk, is needed. It holds only the branching order of the species (the chart draws it without branch lengths), written by hand from the current consensus on eukaryote relationships rather than taken from TimeTree, whose tree paired *Dictyostelium* with *Plasmodium*. *Dictyostelium* (Amoebozoa) groups with the animals and fungi (together, Amorphea), and *Plasmodium* (Alveolata, in SAR) is the outgroup to all of them (Burki et al. 2020, *Trends in Ecology & Evolution* 35:43–55; Adl et al. 2019, *Journal of Eukaryotic Microbiology* 66:4–119). The vertebrate and invertebrate groupings follow NCBI Taxonomy.

`tests/check_species_tree.R` checks that the tree holds the 15 species and that each of these groups is one branch; CI runs it. A species added to the release needs a place in the tree and in that check.

To run this script, provide the following parameter in a script as follows:

```
Rscipt run.R --help
```

```
Usage:
  run.R [options] <release_date>
  run.R (-h | --help)
  run.R --version

Options:
  -h --help      Show this screen.
  --version      Show version.
  --host=<host>   Neo4j host [default: localhost]
  --port=<port>   Neo4j port [default: 7687]
  --user=<user>   Neo4j username [default: neo4j]
  --password=<password> The password for neo4j database
  --no-html    Set of you don't want to generate the interactive html file [default: FALSE]
  --output=DIR  Folder to put output files into [default: output]
  --tree=FILE    The species tree file [default: species_tree.nwk]
```
## After running the following files should be in the output folder

- release_stats.png
- reaction_release_stats.png
- ordered_release_stats.tsv (re-ordered release_stats file. The order is based on the tree)
- ordered_release_stats.html
- release_stats.html (if need_html is set as TRUE)
- release_stats_files (if need_html is set as TRUE. A folder contains required JavaScript libraries)
- summary_stats.json
- species_tree.nwk (the species tree the table is ordered by, for the website's dendrogram)



Reaction release stats are placed here: [https://reactome.org/documentation/inferred-events](https://reactome.org/documentation/inferred-events "reaction_release_stat")

release_date should be something like "June 2023" (Quotation marks are needed!)

**Note: To make the interactive html version work, pandoc is needed. Pandoc can be installed by following this doc: https://pandoc.org/installing.html**

## Docker

To create the image:

```bash
make build-image
```

To run the image:

```bash
docker run -v $(pwd)/output:/output --net=host  reactome/statistics-generator:1.0.0 /bin/bash -c 'Rscript run.R "June 2023"'
```

setting "net" equal to "host" will make it so that the statistics-generator has access to the noe4j running on the host.

This repo is being continuously integrated using Jenkins using the Jenkinsfile-ci and the statistics-generator image is stored in ECR.

## Changing what the generator publishes

Changes go through [Spec Kit](https://github.com/github/spec-kit): `/speckit-specify`, `/speckit-plan`, `/speckit-tasks`, then implementation. Specs live in [`specs/`](specs/), and the principles in [`.specify/memory/constitution.md`](.specify/memory/constitution.md). [`specs/001-species-statistics-for-inference`](specs/001-species-statistics-for-inference/spec.md) defines the inferred and curated reaction counts and the species tree, with the reasons for each rule.
