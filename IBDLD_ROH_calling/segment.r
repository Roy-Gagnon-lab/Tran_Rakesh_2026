library(data.table)

#multiple segments for same ind are stored on same line
getseg = function(line) {
    line = line[6:length(line)]
    nseg = length(line)/6
    start = line[0:(nseg-1) * 6 + 1]
    end   = line[0:(nseg-1) * 6 + 2]
    nsnp  = line[0:(nseg-1) * 6 + 5]
    kb    = line[0:(nseg-1) * 6 + 6]
    return(list(start=start,end=end, kb=kb, nsnp=nsnp))
}


chr_ = list()
for (chr in 1:22){
    file = paste0("/home/shared/CLSA/ROHs/IBDLD_mohan/IBDLD_out/clsa_23015_MAF05_chr", chr, "_", chr, ".segment")
    #read all lines , each line is element of list
    lines = readLines(file)
    #split each line on tabs (columns)
    lines = lapply(lines, function(x) strsplit(x,"\t")[[1]] )
    #first column is IID
    IID = sapply(lines, '[', 1)
    # 6th and 7th column are start and end positions
    segs = lapply(lines, getseg)
    #set index of data table to IID column
    names(segs) = IID
    #add this chromosomes ROHs to the list by chromosome
    chr_[[chr]] = rbindlist(segs, idcol="IID", use.names=TRUE)
}

#combine all chromosomes into one data.table
ROH = rbindlist(chr_, idcol="chr", use.names=TRUE)
ROH[, end := as.integer(end)]
ROH[, start := as.integer(start)]
ROH[ , nsnp :=as.integer(nsnp)]

# controls have character names, will be set to NA
ROH[, IID := as.integer(IID)]
ROH = ROH [!is.na(IID), ]
# ROH[, kb := (end - start)/1000]

save(ROH, file = "/home/shared/CLSA/ROHs/IBDLD_mohan/IBDLD_ROHs.Rdata")