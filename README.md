# Transposable element libraries for Darwin Tree of Life genomes

This repository holds a classified repeat library and a genome-wide repeat summary for 559 genome assemblies of 493 species sequenced by the Darwin Tree of Life (DToL) project. Ensembl ran RepeatModeler on each assembly and published the raw ("unfiltered") libraries on the [EBI FTP site](https://ftp.ebi.ac.uk/pub/databases/ensembl/repeats/unfiltered_repeatmodeler/species/). We downloaded them, classified every family with RepeatClassifier (RepeatModeler 2.0.5, against the curated Dfam 3.8 consensus library), and then masked each genome with RepeatMasker 4.1.7-p1, using only that species' own library.

The data are meant for comparative work on transposable elements (TEs): how much of a genome they make up, which kinds are present, and how that varies between groups of species.

## Getting the data

```bash
git clone https://github.com/ARU-life-sciences/te_analysis_dtol.git
```

The repository is large (over 1 GB to download). Everything needed for the analyses below is in the clone, and nothing in `src/` needs to be run: those scripts record how the data were made (see `src/README.md`).

## Which species are here

The dataset is mostly insects, and Lepidoptera (moths and butterflies) alone are more than half of it.

| group | species | breakdown |
| ----- | ------: | --------- |
| Insects | 427 | Lepidoptera 278, Diptera 60, Hymenoptera 45, Coleoptera 31, seven other orders 13 |
| Plants | 22 | 21 flowering plants, 1 liverwort |
| Vertebrates | 23 | 9 mammals, 7 ray-finned fish, 4 birds, 2 amphibians, 1 catshark |
| Molluscs | 10 | 6 gastropods, 4 bivalves |
| Annelids | 5 | 4 polychaetes, 1 earthworm |
| Other invertebrates | 6 | a spider, a parasitic barnacle, a starfish, a sea anemone, a stalked jellyfish, a bryozoan |

Only the four big insect orders have 30 or more species. Within Lepidoptera, several families are large enough to compare on their own: Noctuidae (82 species), Geometridae (45), Tortricidae (22), Erebidae (18), Nymphalidae (18), Crambidae (13) and Lycaenidae (10). Hoverflies (Syrphidae, 30 species) are half of the Diptera.

`src/taxa_higher_ranks.tsv` gives the taxonomy of every species, from domain to genus. Join it to your own results on its `species_slug` column, which matches the directory names under `data/`.

## Directory structure

```bash
data/<species>/<assembly_accession>/
    input/<assembly>.repeatmodeler.fa.classified        # classified repeat library
    results/repeatmasker/<assembly>.genome.fasta.tbl    # RepeatMasker summary
# for example
data/zygaena_filipendulae/GCA_907165275.1/
```

The classified library is the "what's here" list: one consensus sequence per repeat family found in that genome. The `.tbl` is the "how much" summary: the share of the genome covered by each repeat class, computed by running RepeatMasker against that species' own library.

| other files | contents |
| ----------- | -------- |
| `src/taxa_higher_ranks.tsv` | taxonomy for every species (NCBI taxonomy, via taxonkit) |
| `src/taxa_class.tsv` | metadata from GoaT: genome size, assembly level and span, chromosome number (read the caveats below first) |
| `src/*.sh`, `src/*.py` | how the data were downloaded, classified and masked |

Per-base RepeatMasker annotations (`.out` and `.gff` files, with the coordinates of every repeat copy) exist for all 539 assemblies that have a `.tbl`, but they are too big for git. Ask your supervisor if you need them.

## Reading a library

Each FASTA record is one repeat family, and its header looks like this:

```
>rnd-6_family-511#DNA/hAT ( Recon Family Size = 56, Final Multiple Alignment Size = 54 )
```

`rnd-6` is the RepeatModeler discovery round. Each round samples more of the genome than the last, so later rounds tend to find rarer, lower-copy families. `family-511` is the family's number within that round, and `DNA/hAT` is the class and superfamily that RepeatClassifier assigned (a DNA transposon of the hAT superfamily). The text in brackets records how many copies went into the consensus; it is not part of the class. Families that could not be classified are labelled `Unknown`.

To count the families in each class for one library, take the first word of each header and keep what follows the `#`:

```bash
f=data/zygaena_filipendulae/GCA_907165275.1/input/GCA_907165275.1.repeatmodeler.fa.classified
grep '^>' "$f" | cut -d' ' -f1 | cut -d'#' -f2 | sort | uniq -c | sort -rn
#   1746 Unknown
#    249 RC/Helitron
#    100 LINE/L2
#    ...
```

Splitting on `#` without first dropping the bracketed text gives hundreds of thousands of spurious "classes".

## Reading a `.tbl`

Each `.tbl` is a short text report. Percentages are of the whole assembly, whose length is given as `total length` at the top; that is also the best genome size to use for these data (see below). Use the "length occupied" column rather than "number of elements", which counts fragments only approximately.

The classes in the table do not match the library labels one to one. `RC/Helitron` families are counted under Rolling-circles, `PLE/Penelope` under Penelope and `Unknown` under Unclassified. The small RNA, satellite, simple repeat and low complexity lines are not TEs.

Two summary lines are not what they look like:

- **Retroelements** is SINEs + LINEs + LTR elements only. Penelope is printed beneath it but not counted in it.
- **Total interspersed repeats** is Retroelements + Penelope + DNA transposons + Unclassified. It leaves out Rolling-circles (Helitrons), which cover a median 6.9% of the genome in Lepidoptera (up to 21.7%) against 0.1% in Hymenoptera and 0.4% in Coleoptera. Taken at face value, it would understate TE content most in the largest group and skew any comparison between orders.

So for total TE content, add the two together:

```
total TE %  =  Total interspersed repeats %  +  Rolling-circles %
```

This holds exactly for all 539 tables. Measured this way, TEs cover between 6.7% and 78.0% of these assemblies (median 49.6%).

## Things to know before you start

**Most families are unclassified, and how many depends on the group.** Two-thirds (65.6%) of the 1.7 million families in these libraries are `Unknown`. The share depends mostly on how well a group is represented in Dfam, not on its biology: the median per library is 9% for mammals, 46% for birds, 55% for ray-finned fish, 65% for insects and 78% for flowering plants. In the `.tbl` summaries, unclassified repeats are a median 46% of all interspersed repeats in insects and 47% in flowering plants, against 3% in mammals. Comparing class make-up between distant groups therefore mostly measures classification. Compare within one group (within Lepidoptera, for example), and report the unclassified share alongside every result.

**Some species have more than one assembly.** 61 species have two or three, mostly successive versions of the same assembly (e.g. `GCA_927399475.1` and `GCA_927399475.2`). Use one per species, normally the highest version that has a `.tbl`; otherwise those species count twice.

**Twenty assemblies have no `.tbl`**, which leaves 16 species with no RepeatMasker summary at all, among them several large vertebrate genomes (otter, orca, rat, brown trout, both squirrels, common frog, catshark). The classified library is there for all 559.

**Use the assembly length as genome size**, not the `genome_size` column of `src/taxa_class.tsv`. Most of those values are GoaT estimates inferred from related species rather than measurements: 387 of its 504 rows share the same value with at least two other species. That table also has duplicate and subspecies rows, and misses five species whose names have changed (e.g. *Inachis io*, now *Aglais io*).

**The libraries are raw, uncurated RepeatModeler output.** Some families may be multi-copy host genes rather than TEs. The number of families found also depends on assembly quality and genome size, so treat family counts with care. And because each genome was masked with its own library only, not with Dfam, the percentages will differ from published figures for the same species.

**Related species are not independent data points.** 82 noctuid moths are not 82 independent tests of a hypothesis. At the least, check that a pattern holds within families as well as across them. Better, use a phylogenetic comparative method such as phylogenetic generalised least squares (the R packages `caper` or `phylolm`).

**Five species have no order** in `taxa_higher_ranks.tsv`: four gastropods and the barnacle *Sacculina carcini*, which have no order rank in NCBI taxonomy. Group them by family instead.

## Undergraduate project: comparing transposable elements across species

Transposable elements are DNA sequences that copy themselves to new places in their host's genome. They make up anywhere from a few per cent to most of a eukaryote genome (7% to 78% of the assemblies here), and their gains and losses are a main reason why genome size varies so much between species. Yet for almost all species nobody has looked at which TEs are present or how much of the genome they occupy. The DToL genomes make it possible to compare TE landscapes across hundreds of related species, and this project uses them to do that for one group.

### 1. Choose a group

Pick a group with at least 30 species (see the table above): Lepidoptera, Diptera, Hymenoptera or Coleoptera, or compare families within Lepidoptera. Use one assembly per species.

Plants: only 22 plant species are here at the moment, too few for a project on their own. About 470 more plant species have RepeatModeler libraries in the same Ensembl source and could be classified and added, so if you want to work on plants, talk to your supervisor first.

### 2. Build one table

Whatever question you choose, start by turning the `.tbl` files for your group into one table: a row per species, with assembly length, total TE % (computed as above), the % for each class (SINEs, LINEs, LTR elements, Penelope, DNA transposons, Rolling-circles, Unclassified), and the taxonomy from `src/taxa_higher_ranks.tsv`. Plot it before testing anything. This takes most people the first couple of weeks, and every option below builds on it.

### 3. Ask a question

Roughly in order of difficulty:

- **TE content (from the `.tbl` table).** Does total TE content increase with genome size within your group? Do families or orders differ in which classes dominate, for example the high Helitron content of Lepidoptera? This is mostly parsing, plotting and linear models.
- **TE diversity (from the libraries).** Count families per class in each library and compare diversity between groups, as the number of classes present or as a diversity index (e.g. Shannon's) over classes. The difficulty lies in the caveats above: unclassified families, and family counts that rise with assembly quality. Show that your result survives them, for instance by repeating it with classified families only.
- **TE distribution (from the per-base `.out` files; ask your supervisor for them).** Compute TE density in windows along each chromosome and ask whether TEs are concentrated in particular regions, such as near chromosome ends or on sex chromosomes. This needs more programming (`bedtools`, or `GenomicRanges` in R).

### Skills and set-up

You will need the command line (bash) to handle files, and R (tidyverse and ggplot2) for analysis and plots, plus some statistics: linear models, and ideally a phylogenetic comparative method. The first two options run on a laptop; only the distribution option needs more disk space and memory.

### Reading

- Wells JN & Feschotte C (2020). A field guide to eukaryotic transposable elements. *Annual Review of Genetics*. A readable overview of what TEs are and how they are classified.
- Wicker T et al. (2007). A unified classification system for eukaryotic transposable elements. *Nature Reviews Genetics*. The class/superfamily scheme behind labels like `DNA/hAT`.
- Flynn JM et al. (2020). RepeatModeler2 for automated genomic discovery of transposable element families. *PNAS*. How the libraries here were built, and their limits.
- Storer J et al. (2021). The Dfam community resource of transposable element families, sequence models, and genome annotations. *Mobile DNA*. The reference database used for classification.
- Petersen M et al. (2019). Diversity and evolution of the transposable element repertoire in arthropods with particular reference to insects. *BMC Evolutionary Biology*. A broad comparison of TE content across insects, with methods close to this project's.
- Kidwell MG (2002). Transposable elements and the evolution of genome size in eukaryotes. *Genetica*.
- Felsenstein J (1985). Phylogenies and the comparative method. *American Naturalist*. Why related species are not independent.
