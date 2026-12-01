# This is for the data from https://projects.ensembl.org/darwin-tree-of-life/
# 
# 1) build a taxa file (strip path + extension, convert _ -> space)
for f in ../data/*; do
  b=$(basename "$f")
  b=${b%.*}
  printf '%s\n' "${b//_/ }"
done > taxa.txt

# 2) query GoaT in one go; ranks up to "class" gives: superkingdom..class columns
goat-cli taxon search -f taxa.txt -R class --size 500 > taxa_class.tsv

# 3) full NCBI taxonomy (domain..genus) per species directory, keyed on the
#    directory name. Needs taxonkit >= 0.20 (reformat2, NCBI "domain" rank) and
#    an NCBI taxdump in ~/.taxonkit. The committed taxa_higher_ranks.tsv was
#    reproduced exactly with taxonkit 0.20.0 and the taxdump of 2025-07-29;
#    a newer taxdump may rename taxa (e.g. Accipiter gentilis -> Astur gentilis).
#    scientific_name is the species-level name, so subspecies directories
#    (aquila_chrysaetos_chrysaetos) get the species.
{
  printf 'species_slug\ttaxon_id\tdomain\tkingdom\tphylum\tclass\torder\tfamily\tgenus\tscientific_name\n'
  for d in ../data/*/; do
    slug=$(basename "$d")
    printf '%s\t%s\n' "$slug" "${slug//_/ }"
  done |
    taxonkit name2taxid -i 2 |
    awk -F'\t' '$3 != ""' |
    taxonkit reformat2 -I 3 -f '{domain}\t{kingdom}\t{phylum}\t{class}\t{order}\t{family}\t{genus}\t{species}' |
    cut -f1,3-
} > taxa_higher_ranks.tsv


# this is for the data from https://ftp.ebi.ac.uk/pub/databases/ensembl/repeats/unfiltered_repeatmodeler/species/
# I.e. all unflitered repeatmodeler content out there, on ebi
# curl https://ftp.ebi.ac.uk/pub/databases/ensembl/repeats/unfiltered_repeatmodeler/species/c \
#   | awk -F"href" '{print $2}' \
#   | cut -d/ -f1 \
#   | cut -d'"' -f2 > taxa_ebi.txt

# # split and sanitise
# split -l 500 -d -a 3 taxa_ebi.txt taxa_ebi
# # sanitise the files, no blank lines, no numbers
# for chunk in taxa_ebi*; do
#   sed -i '/^$/d' "$chunk"
#   sed -i '/^[0-9]/d' "$chunk"
#   # and also lines with periods in them
#   sed -i '/\./d' "$chunk"
#   # and also any lines not starting with a letter
#   sed -i '/^[^A-Za-z]/d' "$chunk"
#   # and replace all underscores with spaces
#   sed -i 's/_/ /g' "$chunk"
# done

# for chunk in taxa_ebi*; do
#   # wait a couple of seconds to avoid overloading the server
#   sleep 2
#   goat-cli taxon search -f "$chunk" -R family --size 500
# done > taxa_class_ebi.tsv

# inspect the output, get 10 species per plant family or something?
# the data can then be downloaded from the same site:
# https://ftp.ebi.ac.uk/pub/databases/ensembl/repeats/unfiltered_repeatmodeler/species/
# and classified with RepeatClassifier
#
# I think the output should be kept separate from the DToL ones, perhaps in a separate data dir
