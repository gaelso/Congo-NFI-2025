
nfma_core <- readRDS("data/nfma_core.rds")

tract_init   <- nfma_core$F1_Tract
plot_init    <- nfma_core$F2_Plot
subplot_init <- nfma_core$F4_SubPlots
lus_init     <- nfma_core$F5_LUS
tree_init    <- nfma_core$F3_Trees

lu_codes <- read_csv("data/ancillary/landuse-codes.csv", show_col_types = F)

sf_country <- st_read("data/ancillary/gadm41_COG_0.json")
