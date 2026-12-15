# The species tree orders the statistics table and is drawn beside it on the
# website. It holds only the branching order, from the current consensus on
# eukaryote relationships (see README.md); this check fails if an edit breaks
# a group every source agrees on.
#
#   Rscript tests/check_species_tree.R [tree file]

suppressPackageStartupMessages(library("ape"))

args <- commandArgs(trailingOnly = TRUE)
tree_file <- if (length(args) > 0) args[1] else "reactome-stats-package/species_tree.nwk"
tree <- read.tree(tree_file)

species <- c(
  "Homo_sapiens", "Mus_musculus", "Rattus_norvegicus", "Canis_familiaris", "Bos_taurus",
  "Sus_scrofa", "Gallus_gallus", "Xenopus_tropicalis", "Danio_rerio",
  "Drosophila_melanogaster", "Caenorhabditis_elegans", "Saccharomyces_cerevisiae",
  "Schizosaccharomyces_pombe", "Dictyostelium_discoideum", "Plasmodium_falciparum"
)
mammals <- c("Homo_sapiens", "Mus_musculus", "Rattus_norvegicus",
             "Canis_familiaris", "Bos_taurus", "Sus_scrofa")
vertebrates <- c(mammals, "Gallus_gallus", "Xenopus_tropicalis", "Danio_rerio")
animals <- c(vertebrates, "Drosophila_melanogaster", "Caenorhabditis_elegans")
opisthokonts <- c(animals, "Saccharomyces_cerevisiae", "Schizosaccharomyces_pombe")

groups <- list(
  "Murinae" = c("Mus_musculus", "Rattus_norvegicus"),
  "Euarchontoglires" = c("Homo_sapiens", "Mus_musculus", "Rattus_norvegicus"),
  "Cetartiodactyla" = c("Bos_taurus", "Sus_scrofa"),
  "Laurasiatheria" = c("Canis_familiaris", "Bos_taurus", "Sus_scrofa"),
  "Mammalia" = mammals,
  "Amniota" = c(mammals, "Gallus_gallus"),
  "Tetrapoda" = c(mammals, "Gallus_gallus", "Xenopus_tropicalis"),
  "Vertebrata" = vertebrates,
  "Ecdysozoa" = c("Drosophila_melanogaster", "Caenorhabditis_elegans"),
  "Metazoa" = animals,
  "Fungi" = c("Saccharomyces_cerevisiae", "Schizosaccharomyces_pombe"),
  "Opisthokonta" = opisthokonts,
  # Dictyostelium (Amoebozoa) joins the opisthokonts, and Plasmodium (SAR) is
  # the outgroup to all of them.
  "Amorphea" = c(opisthokonts, "Dictyostelium_discoideum")
)

problems <- character(0)
if (!setequal(tree$tip.label, species) || anyDuplicated(tree$tip.label) > 0) {
  problems <- c(problems, paste("the tips are not the 15 species:",
                                paste(sort(tree$tip.label), collapse = ", ")))
}
if (!is.rooted(tree)) problems <- c(problems, "the tree is not rooted")
# Each split names two branches: a node with three or more would leave their
# order unsaid, and the groups below could not tell.
if (!is.binary(tree)) problems <- c(problems, "a node has more than two branches")
for (name in names(groups)) {
  if (!is.monophyletic(tree, groups[[name]])) {
    problems <- c(problems, paste(name, "is not one group"))
  }
}

if (length(problems) > 0) {
  cat(paste0("species tree: ", problems, "\n"), sep = "")
  quit(status = 1)
}
cat("species tree: all", length(groups), "groups hold\n")
