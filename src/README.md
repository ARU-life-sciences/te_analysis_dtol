# How the data were made

You don't need to run anything here to use the data; this records how `data/` was built. Run the commands from the repository root unless stated otherwise. The jobs ran on the Sanger farm (LSF), with the repeat tools installed under `/software/team301/repeat-annotation`. The scrapers need Python with `requests` and `beautifulsoup4`.

There are two sources of RepeatModeler libraries, both produced by Ensembl:

- the DToL project page, https://projects.ensembl.org/darwin-tree-of-life/, which links 559 libraries. These are the ones in `data/`.
- the full EBI directory, https://ftp.ebi.ac.uk/pub/databases/ensembl/repeats/unfiltered_repeatmodeler/species/, with 6,981 libraries for 3,796 species. These have not been downloaded yet.

## DToL libraries (`data/`)

```bash
# 1. list the library URLs (one per line; the count goes to stderr)
python src/scrape_ensembl_dtol.py > src/repeatmodeler_links_ensembl_dtol.tsv

# 2. download and classify each library: one LSF job per URL running
#    src/run_one.sh (RepeatClassifier from RepeatModeler 2.0.5), which writes
#    data/<species>/<assembly>/input/<assembly>.repeatmodeler.fa.classified
bash src/submit_all_lsf.sh

# 3. mask each genome with its own library: one LSF job per URL running
#    src/run_repeatmasker_one.sh (RepeatMasker 4.1.7-p1, rmblast, -xsmall -gff),
#    which stages the INSDC assembly via speciesops and writes
#    data/<species>/<assembly>/results/repeatmasker/
bash src/submit_repeatmasker_all_lsf.sh

# 4. taxonomy tables: taxa.txt, taxa_class.tsv (GoaT) and
#    taxa_higher_ranks.tsv (taxonkit; see the comments in the script)
cd src && bash get_higher_ranks.sh
```

Both submit scripts skip assemblies that are already done, so they can be re-run after failures. The RepeatMasker script sizes each job's memory from the staged genome; 20 assemblies, mostly large vertebrate genomes, still have no RepeatMasker output.

## EBI libraries (not yet done)

```bash
# writes repeatmodeler_links.tsv itself (species_dir, url) and prints progress
# to stdout, so don't redirect its output into that file
cd src && python scrape_all_ebi.py
```

The plan is to filter these to Viridiplantae (about 470 species), download and classify them as above, and keep them separate from the DToL set in `data_ebi/`. The commented block at the end of `get_higher_ranks.sh` has a start on the taxonomy for them.
