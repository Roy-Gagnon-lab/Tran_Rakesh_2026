library(data.table)
annotations <- fread("/home/shared/CLSA/Mohan/VEP_annotation/VEP_output/VEP_output_chr1.txt", skip = "#Uploaded_variation")
keep = c("Location", "Gene", "Feature", "Feature_type", "Consequence", "IMPACT", "VARIANT_CLASS",
        "SYMBOL", "BIOTYPE", "SIFT")
cols <- c("Location", "Gene", "Feature_type", "Consequence", "IMPACT", "VARIANT_CLASS",
        "SYMBOL", "BIOTYPE", "SIFT")
annotations <- annotations [ , ..keep]
annotations [, (cols) := lapply(.SD, as.factor), .SDcols = cols]

for (i in 2:22){
    f = paste0("/home/shared/CLSA/Mohan/VEP_annotation/VEP_output/VEP_output_chr", i, ".txt")
    f = fread(f, skip = "#Uploaded_variation")
    f <- f [ , ..keep]
    f[, (cols) := lapply(.SD, as.factor), .SDcols = cols]
    annotations <- rbind(annotations, f)
}
save(annotations, file="/home/shared/CLSA/Mohan/VEP_annotation/VEP_output.Rdata")
# load("VEP_output.Rdata")
# annotations <- unique(annotations[, Location , by = .(Gene, Consequence, IMPACT, VARIANT_CLASS, SYMBOL, BIOTYPE, SIFT)])
# save(annotations, file= "VEP_output2.Rdata")
