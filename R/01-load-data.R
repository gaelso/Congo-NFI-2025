
nfma_core <- readRDS("data/nfma_core.rds")

tract_init   <- nfma_core$F1_Tract
plot_init    <- nfma_core$F2_Plot
subplot_init <- nfma_core$F4_SubPlots
lus_init     <- nfma_core$F5_LUS
tree_init    <- nfma_core$F3_Trees

species_scientific <- nfma_core$C_SpeciesScientific
species_common <- nfma_core$C_SpeciesCommon


lu_codes <- read_csv("data/ancillary/landuse-codes.csv", show_col_types = F)


sf_country <- st_read("data/ancillary/gadm41_COG_0.json")

cafi_landuse <- terra::rast("data/ancillary/CAFI_LC_2015_19_sinu.tif")
cafi_landuse
crs(cafi_landuse)

cafi_lucode = tibble(
  lu_id = 1:19,
  lu_name =c(
    "Forêt Dense",
    "Forêt Dense Sèche",
    "Forêt Secondaire",
    "Forêt Claire Sèche",
    "Forêt Sub-Montagnarde",
    "Forêt Montagnarde",
    "Mangrove",
    "Forêt Marécageuse",
    "Forêt Galérie",
    "Plantation Forestière Mature",
    "Savane Arborée",
    "Savane Arbustive",
    "Savane Herbacée",
    "Prairie Aquatique",
    "Sols Nus - Végétation Éparse",
    "Terres Cultivées",
    "Zones Bâties",
    "Eau",
    "Autre"
  )
)
