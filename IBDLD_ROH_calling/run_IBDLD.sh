
# plink --bfile /home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3 --keep keep_23015.txt --maf 0.05 --recode --out clsa_23015ind_MAF05
# awk '{print $1" "$1" "$1" "$1}' keep_23015.txt > study_sample.txt

for chr in {1..22}
do
    plink --bfile /home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3 --keep keep_23004.txt --chr $chr --maf 0.05 --recode --out clsa_23004ind_MAF05_chr$chr
    /home/shared/software/IBDLDv3.38.1/ibdld -method GIBDLD -r 8000 -o clsa_23004_MAF05_chr$chr -plink /home/shared/CLSA/ROHs/IBDLD_mohan/clsa_23004_ind_MAF05_chr$chr.ped -m /home/shared/CLSA/ROHs/IBDLD_mohan/clsa_23004ind_MAF05_chr$chr.map -s study_sample.txt -ploci 10 -hbd -segment
done

# find . -name 'clsa_*' -print0 | xargs -0 mv -t ./IBDLD_out/