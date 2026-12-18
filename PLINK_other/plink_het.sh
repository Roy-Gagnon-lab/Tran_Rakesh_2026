for chr in {1..22}
do
    plink --bfile /home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3 --keep ../keep_23004.txt \
    --maf 0.01 --extract ../QC_marker_keep.txt --chr $chr --het --out $chr
done
