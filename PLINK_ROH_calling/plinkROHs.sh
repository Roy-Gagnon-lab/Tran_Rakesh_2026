# plink --bfile /home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3  \
#       --extract QC_marker_keep.txt --indep-pairwise 1000kb 0.1 --out prune1000kb_01

# plink --bfile /home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3 \
#       --extract QC_marker_keep.txt --indep-pairwise 500kb 1 0.5 --out prune500kb_05

# plink --bfile /home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3 \
#       --extract QC_marker_keep.txt --indep-pairwise 500kb 1 0.3 --out prune500kb_03

# plink --bfile /home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3  \
#       --extract QC_marker_keep.txt --indep-pairwise 500kb 1 0.1 --out prune50kb_01

plink --bfile /home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3  \
      --extract QC_marker_keep.txt --keep keep_23004.txt --maf 0.05 \
      --indep-pairwise 100kb 1 0.25 --out prune_maf05_indep_100kb_r25


# sliding window ROH :
#  --homozyg				launch estimation of runs of homozygosity
#  --homozyg-window-kb		5000 size of the sliding window
#  --homozyg-window-snp		50 nb SNP the window slides
#  --homozyg-snp			100	min consecutive SNPs for a segment to be called as homozygous
#  --homozyg-kb			    1000 min Kb for a segment to be called as homozygous
#  --homozyg-gap			1000 if two SNPs within a segments are too far apart (measured in kb), that segment can be split in two
#  --homozyg-density		50 specify the required minimum density (in kb, i.e. 1 SNP per 50 kb)
#  --homozyg-window-missing	2 number of missing calls allowed in window
#  --homozyg-window-het		0 number of heterozygotes allowed in a window

paramROH="--homozyg --homozyg-window-snp 50 \
--homozyg-window-het 0 --homozyg-window-missing 2 --homozyg-kb 500 --homozyg-snp 50 \
--homozyg-density 50 --homozyg-gap 1000"

plink --bfile /home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3 \
        --keep keep_23004.txt --extract prune_maf05_indep_100kb_r25.prune.in \
        $paramROH --out ROHs_maf05_LD100kb_r25
