# make the VEP input files from the CLSA .bim file

library(data.table)

# MQC <- fread("/home/shared/CLSA/GeneticDataRelease3/clsa_mqc_v3.txt")
# MQC[ , sum(rs_id == "---"), ] 39475
# cat(MQC[rs_id != "---",rs_id, ], file="rsid.txt", sep="\n")

SNPs <- fread("/home/shared/CLSA/GeneticDataRelease3/clsa_gen_v3.bim", header=FALSE,
            select = c(1,4,5,6))
names(SNPs) <- c("chr", "start", "alt", "ref")
SNPs[, end := start, ]
#an insertion will have the ref as "-"
#insertions need to have START = END + 1
SNPs[ref == "-", start := end + 1, ]
#if the ref allele has length > 1 need to increase the length
SNPs[nchar(ref) > 1, end := end + nchar(ref) - 1, ]
SNPs[, allele := paste0(ref, "/", alt),]
SNPs[, strand := "+" , ]
SNPs <- SNPs[, c("chr", "start", "end", "allele", "strand"), ]
for (i in 1:22){
    file = paste0("./VEP_input/VEP_input_chr",i,".txt")
    fwrite(SNPs[ chr == i, , ], file = file, sep=" ", col.names = FALSE)
}
