# TAPIS_corrected
The script `alignPacBio_correction.py` aligns full-length transcripts to the genome based on GMAP. It calls `cleanAlignments.py` (to remove failed alignment segments) and `convertSam.py` (which uses `samtools` for format conversion, sorting, and indexing). The resulting `aligned.bam` file is then input into `run_tapis.py` for analysis of alternative splicing and alternative polyadenylation (APA). However, during actual operation, `alignPacBio.py` encountered issues such as failed script calls and broken pipe errors. Therefore, the script was modified and renamed to `alignPacBio_correction.py`, which can also accept `.fq` files as input.

## 1.alignPacBio_correction.py
```
python2 alignPacBio_correction.py -h
usage: alignPacBio_correction.py [-h] [-v] [-i ITERATIONS] [-e EDR] [-o OUTDIR] [-p PROCS] [-K MAXINTRON]
                                 indexesDir indexName reference fasta

Iteratively fix aligned reads using reference genome

positional arguments:
  indexesDir            Directory to gmap indexes
  indexName             Name of gmap index
  reference             Reference sequence
  fasta                 Reads to align

optional arguments:
  -h, --help            show this help message and exit
  -v, --verbose         Verbose mode
  -i ITERATIONS, --iterations ITERATIONS
                        Number of alignment iterations, default=3
  -e EDR, --edr EDR     Edit distance ratio, default=0.10
  -o OUTDIR, --outdir OUTDIR
                        Output directory, default=./filtered
  -p PROCS, --procs PROCS
                        Number of processors, default=1
  -K MAXINTRON, --maxIntron MAXINTRON
                        Maximum intron length for gmap, default=8000
```
## 2.run_tapis.py
```
python2 run_tapis.py -h

usage: run_tapis.py [-h] [-v] [-p] [-o OUTDIR] [-t TRIMMAX] [-w W]

                    [-m MINDIST] [-s MINSUPPORT]

                    geneModel bamfile



Assemble transcripts from PacBio alignments



positional arguments:

  geneModel             Gene models annotation file (GFF/GTF)

  bamfile               Aligned reads file (sorted and indexed)



optional arguments:

  -h, --help            show this help message and exit

  -v, --verbose         Verbose mode

  -p, --plot            Plot novel gene graphs and poly(A) figures, default is

                        no plotting

  -o OUTDIR, --outdir OUTDIR

                        Output directory for TAPIS results, default=tapis_out

  -t TRIMMAX, --trimMax TRIMMAX

                        Maximum length of read trimming to tolerate on 3' end

                        of reads, default=5

  -w W, --w W           Width of peaks when searching for poly(A) sites,

                        default=5

  -m MINDIST, --minDist MINDIST

                        Minimum distance between any two poly(A) sites,

                        default=20

  -s MINSUPPORT, --minSupport MINSUPPORT

                        Minimum number of trusted reads supporting a poly-A

                        site, default=2
```
## 3.test
The alignment process using GMAP takes a particularly long time, so a smaller `basic.reads.1.fa` file is used as a [test](https://github.com/Badman1025/TAPIS_corrected/tree/main/test) reference.
```
tree ./2.alignPacBio #result of alignPacBio_correction
./2.alignPacBio
├── aligned.bam
└── temp_dir
    ├── basic_filtered_r1.fa
    ├── basic_filtered_r2.fa
    ├── basic_filtered_r3.fa
    ├── basic_fixed_r1.bam
    ├── basic_fixed_r1.fa
    ├── basic_fixed_r2.bam
    ├── basic_fixed_r2.fa
    ├── basic_fixed_r3.bam
    ├── basic_fixed_r3.fa
    ├── basic_r1.bam
    ├── basic_r1.log
    ├── basic_r2.bam
    ├── basic_r2.log
    ├── basic_r3.bam
    ├── basic_r3.log
    ├── basic_unaligned_r1.fa
    ├── basic_unaligned_r2.fa
    ├── basic_unaligned_r3.fa

tree ./TAPIS_result  #result of tapis
./TAPIS_result/
├── assembled.gtf
├── AS_statistics.txt
├── graphs
│   ├── ENSG00000125991.gff
│   └── ENSG00000133703.gff
├── novelGenes.csv
├── novelGenes.fa
├── novelGraphs
│   ├── 12_25207997_25225722_-.pdf
│   ├── 17_64499959_64502038_-.pdf
│   └── 20_35542066_35557636_+.pdf
├── polyAFigures
│   └── ENSG00000125991.png
└── polyA_summary.csv
```
## [4.batch_tapis](https://github.com/Badman1025/TAPIS_corrected/blob/main/batch_tapis.sh)
After resolving various issues, it was found that the starting point is the GMAP alignment. Both `.fq` and `.fa` files can be input into GMAP. Therefore, `alignPacBio_correction.py` can run normally with `.fq` input. If necessary, use the [1.fqToFasta.sh](https://github.com/Badman1025/TAPIS_corrected/blob/main/1.fqToFasta.sh) script to convert `.fq` files to `.fa` files.





















