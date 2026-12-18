library(data.table)
most_severe <- fread("/home/shared/CLSA/Mohan/VEP_annotation/VEP_output2/VEP_output_chr1.txt", skip = "#Uploaded_variation")
keep = c("Location", "Consequence")

most_severe <- most_severe[ , ..keep]
most_severe [, Consequence := as.factor(Consequence), ]

for (i in 2:22){
    f = paste0("/home/shared/CLSA/Mohan/VEP_annotation/VEP_output2/VEP_output_chr", i, ".txt")
    f = fread(f, skip = "#Uploaded_variation")
    f <- f [ , ..keep]
    f[, Consequence := as.factor(Consequence)]
    most_severe <- rbind(most_severe, f)
}

most_severe[ , Location := strsplit(Location, ":") ]
most_severe[, CHR := as.integer(sapply(Location, '[[', 1)) ]
most_severe[, POS := sapply(Location, '[[', 2) ]
most_severe[ , POS := as.integer(sapply(strsplit(POS, "-"), '[[' , 1)) ]
most_severe = most_severe[ , .(CHR, POS, Consequence)]

#annotations
load("/home/shared/CLSA/Mohan/VEP_annotation/VEP_output.Rdata")
SIFT = annotations[ SIFT != '-', .(Location, SIFT)]
rm(annotations)
SIFT[, Location := as.character(Location)]
SIFT[, SIFT := as.character(SIFT)]
SIFT[, Location := strsplit(Location, ":")]
SIFT[, CHR := as.integer(sapply(Location, '[[',1))]
SIFT[, POS := as.integer(sapply(Location, '[[',2))]
SIFT[, Location := NULL]
SIFT = unique(SIFT)
setkey(SIFT, CHR, POS)
SIFT = SIFT[, .(SIFT = max(SIFT)), by = c("CHR", "POS")]
most_severe = SIFT[most_severe, on = c("CHR", "POS")]

SO = fread("./VEP_annotation/SO_consequence_order.txt", header=FALSE)
colnames(SO) = c("conseq", "impact")
most_severe$impact = SO$impact[match(most_severe$Consequence , SO$conseq)]
save(most_severe, file="/home/shared/CLSA/Mohan/VEP_annotation/most_severe.Rdata")

#--------
load("/home/shared/CLSA/Mohan/gnomad/gnomad2.Rdata")
load("/home/shared/CLSA/Mohan/VEP_annotation/VEP_output.Rdata")

annotations = annotations[ , .(Location, SYMBOL)]
annotations = unique(annotations)

annotations = annotations[ SYMBOL %in% gnomad$gene, ]
annotations[ , Location := as.character(Location) ]
annotations[ , Location := strsplit(Location, ":")]
annotations[ , CHR := sapply(Location, '[[', 1)]
annotations[ , POS := sapply(Location, '[[', 2)]
annotations[ , Location := NULL]
annotations[ , CHR := as.integer(CHR) ]
annotations[ , POS := as.integer(sapply(strsplit(POS, "-"), '[[', 1))]

gnomad_genes = annotations
save(gnomad_genes, file="/home/shared/CLSA/Mohan/gnomad/gnomad_genes.Rdata")
#-------
load("/home/shared/CLSA/Mohan/gnomad/gnomad_genes.Rdata")
setkey(most_severe, CHR, POS)
gnomad = gnomad_genes[gnomad, on = c("SYMBOL==gene")]
most_severe = gnomad_genes[most_severe, on = c("CHR","POS")]
most_severe = gnomad[most_severe , on = c("gene==SYMBOL")]
save(most_severe, file="/home/shared/CLSA/Mohan/VEP_annotation/most_severe3.Rdata")

#------------
