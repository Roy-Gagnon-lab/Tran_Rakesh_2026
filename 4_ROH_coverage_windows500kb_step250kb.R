library(data.table)

# get count of ROHs in sliding window across each chromosome. 
# window size = 500kb, step size = 250kb
ROH_hotspots = function(ROH, winsize=500000, stepsize=250000){
  n_ind = length(unique(ROH$IID))
  ROH_windows = list()

  for (chr_ in 1:22){
    # will use the end position of the ROH closest to the end of the chromosome as the end position
    # and add one extra window at the end
    endpos = ROH[chr==chr_, max(end)]
    steps = endpos %/% stepsize
  
    ROH_windows[[chr_]] = list()
    for (i in 0:steps){
      winstart = i * stepsize
      winend   = winstart + winsize
      slice = ROH[(chr==chr_) & (start < winend) & (end > winstart), ]
      ROH_windows[[chr_]][[i + 1]] = slice$kb
    }

    len = length(ROH_windows[[chr_]]) -1
    ROH_windows[[chr_]] =
      data.frame(start = (0:len)*stepsize,
                 end = ((0:len)*stepsize) + winsize,
                 count = sapply(ROH_windows[[chr_]], length),
                 median = sapply(ROH_windows[[chr_]], median),
                 mean = sapply(ROH_windows[[chr_]], mean),
                 prop1000kb = sapply(ROH_windows[[chr_]], function(x) mean(x > 1000)))
  }
  ROH_windows = rbindlist(ROH_windows, idcol="chr")
  ROH_windows[, proportion := NA_real_]
  ROH_windows[count > 0, proportion := count / n_ind]
  ROH_windows[count > 0 , percentile := rank(count)/.N]
  return(ROH_windows)
}

load("ROHs_IBDLD_maf01.Rdata")
setkey(ROH, chr, start, end)
ROH_coverage = ROH_hotspots(ROH)
ROH1500kb_coverage = ROH_hotspots(ROH[kb > 1500, ])
ROH1500kb_coverage[, prop1000kb := NULL]

#split by province of origin
prov = fread("prov.txt")
founder = prov[WGHTS_PROV_COM == 5 | WGHTS_PROV_COM == 9, ADM_GWAS3_COM]
nonfndr = prov[!(WGHTS_PROV_COM == 5 | WGHTS_PROV_COM == 9), ADM_GWAS3_COM]
ROH_cvg_founder = ROH_hotspots(ROH[IID %in% founder, ])
ROH_cvg_nonfndr = ROH_hotspots(ROH[IID %in% nonfndr, ])

#split by sex
males=prov[SEX_ASK_COM == "M", ADM_GWAS3_COM]
females=prov[SEX_ASK_COM == "F", ADM_GWAS3_COM]
ROH_cvg_males = ROH_hotspots(ROH[IID %in% males, ])
ROH_cvg_females = ROH_hotspots(ROH[IID %in% females, ])

# --------- SNP density ----------
# go thorugh our list of all QCed SNPs with MAF > 0.01 and get the density (no. SNPs) per window
# the QCed SNPs with MAF > 0.01 is the set of SNPs used as input for IBDLD
winsize = 500000; stepsize=250000
snps = fread("clsa_mqc_v3.txt")
frq = fread("plink.frq", select="MAF")
snps$frq = frq
snps = snps[hwe_disc==0 & ctl_disc==0 & sex_disc==0 & indel==0 & frq > 0.01, .(CHR=chromosome, POS=position)]
setkey(snps, CHR, POS)

# ------------- gene density ---------------
gene_table = fread("GCF_000001405.25_GRCh37.p13_feature_table.txt")
gene_table = gene_table[class == "protein_coding", .(chromosome, start, end, symbol, name)]
setnames(gene_table, "chromosome", "CHR")
gene_table[, CHR := as.integer(CHR)]
gene_table = gene_table[ ! is.na(CHR), ]
setkey(gene_table, CHR, start)

# ----- add snp density and gene density per window ---- 
window_info = list()
for (chr_ in 1:22){
  nsteps = snps[CHR == chr_, max(POS)] %/% stepsize
  win_info = data.frame(start = (0:nsteps) * stepsize)
  win_info$end = win_info$start + winsize
  win_info$nsnp = NA
  win_info$ngene = NA
  chr_idx1 = snps[.(CHR=chr_), which=TRUE]
  chr_idx2 = gene_table[.(CHR=chr_), which=TRUE]
  
  for (i in 1:nrow(win_info)){
    start_ = win_info$start[i] ; end_ = win_info$end[i]
    win_info$nsnp[i] = snps[chr_idx1][POS >= start_ & POS < end_, .N]
    win_info$ngene[i] = gene_table[chr_idx2][start < end_ & end > start_, .N]
  }
  window_info[[chr_]] = win_info
}
window_info = rbindlist(window_info, idcol="chr")

save(ROH_coverage, ROH1500kb_coverage, ROH_cvg_founder, ROH_cvg_nonfndr, ROH_cvg_females, ROH_cvg_males, window_info, file="4_ROH_coverage_windows500kb_step250kb.Rdata")


