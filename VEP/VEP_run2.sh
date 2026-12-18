#! /bin/bash
for i in {1..22}; do
    /home/shared/ensembl-vep/vep --assembly GRCh37 --cache  --dir /home/shared/ensembl-vep/cache/ --fork 4 --input_file ./VEP_input/VEP_input_chr${i}.txt --output_file ./VEP_output2/VEP_output_chr${i}.txt --most_severe --tab
done