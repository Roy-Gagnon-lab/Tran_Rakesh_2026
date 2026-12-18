bfile="/home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3"
keepfile="/home/shared/CLSA/Tran_Rakesh_2026/keep_23004.txt"
MQC="/home/shared/CLSA/Tran_Rakesh_2026/QC_marker_keep.txt"

plink --bfile $bfile --keep $keepfile --exclude exclude_region_PCA.txt \
    --extract $MQC --maf 0.01 --indep-pairwise 50 5 0.2 \
    --out clean_prune

plink --bfile $bfile --keep $keepfile --extract clean_prune.prune.in --make-bed --out clean_prune_bed 

plink --bfile clean_prune_bed --keep NFL.txt --make-rel --pca 20 --out pca_NFL
plink --bfile clean_prune_bed --keep QC.txt --make-rel --pca 20 --out pca_QC

#output files for admixture
plink --bfile clean_prune_bed --keep NFL.txt --make-bed --out clean_prune_bed_NFL
plink --bfile clean_prune_bed --keep QC.txt --make-bed --out clean_prune_bed_QC

