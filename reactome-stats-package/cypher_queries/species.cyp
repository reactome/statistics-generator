MATCH (species:Species)<-[:species]-(ewas:EntityWithAccessionedSequence)-[:referenceEntity]->(rgp:ReferenceGeneProduct)
WITH
   species,
   COUNT(DISTINCT rgp) AS raw_protein_count,
   COUNT(DISTINCT rgp.identifier) AS protein_count
WITH
    species,
    raw_protein_count,
    protein_count,
    raw_protein_count - protein_count AS isoform_count
MATCH (species:Species)<-[:species]-(rle:ReactionLikeEvent)
// A reaction curated in this species so that a human one could be inferred
// from it is evidence for human biology, not this species' own curation.
OPTIONAL MATCH (rle)-[:inferredTo]->(human:ReactionLikeEvent {speciesName: "Homo sapiens"})
WITH
    species,
    raw_protein_count,
    protein_count,
    isoform_count,
    rle,
    COUNT(human) > 0 AS source_of_human
WITH
    species,
    raw_protein_count,
    protein_count,
    isoform_count,
    COUNT(rle) AS reaction_count,
    SUM(CASE WHEN rle.isInferred THEN 1 ELSE 0 END) AS inferred_reaction_count,
    // Curated for this species: its own reactions, not inferred, and (for a
    // species other than human) not the source of a human reaction. A
    // reaction led by another species that lists this one (a human reaction
    // with a mouse protein, say) is not counted.
    SUM(CASE WHEN NOT coalesce(rle.isInferred, false) AND rle.speciesName = species.displayName
             AND (species.displayName = "Homo sapiens" OR NOT source_of_human)
        THEN 1 ELSE 0 END) AS curated_reaction_count
MATCH (species:Species)<-[:species]-(pathway:Pathway)
WITH
    species,
    raw_protein_count,
    protein_count,
    isoform_count,
    reaction_count,
    inferred_reaction_count,
    curated_reaction_count,
    COUNT(pathway) AS pathway_count
MATCH (species:Species)<-[:species]-(complex:Complex)
WITH 
    species,
    raw_protein_count,
    protein_count,
    isoform_count,
    reaction_count,
    inferred_reaction_count,
    curated_reaction_count,
    pathway_count,
    COUNT(complex) AS complex_count
RETURN 
    species.displayName AS SPECIES,
    protein_count AS PROTEINS,
    isoform_count AS ISOFORMS,
    complex_count AS COMPLEXES,
    reaction_count AS REACTIONS,
    pathway_count AS PATHWAYS,
    inferred_reaction_count AS INFERRED_REACTIONS,
    curated_reaction_count AS CURATED_REACTIONS
ORDER BY REACTIONS DESC
