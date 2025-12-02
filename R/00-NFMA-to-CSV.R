
path_mdb <- list.files("data/MDB", pattern = "mdb", full.names = T)

Hmisc::mdb.get(path_mdb, tables = T)

list_table <- c(
  "C-Species OLD", "C-SpeciesCommon", "C-SpeciesFamilyHistory", "C-SpeciesScientific",
  "F1_Fauna", "F1_PopulationMainActivity", "F1_SettlementHistory", "F1_WaterPressure",
  "F1_WaterType", "F1-Tract", "F2-Plot", "F3-Trees", "F4_L2CoppiceShrubs", "F4_L2NWFP", 
  "F4_L2Trees", "F4-SubPlots", "F5_EnvironmentalProblem", "F5_EnvironmentalServices", 
  "F5_FireType", "F5_StandOrigen", "F5_Technology", "F5_TimberExploitation", "F5-Forest",
  "F5-LUS", "F6-ProductsServices", "F6-PS_ActivityChangeReason", "F6-PS_HarvesterAttributes",
  "F6-PS_Sources", "F6-PS_SourcesFocusGroups", "F6-PS_Species", "H-Person-Function-LandUse", 
  "H-Person-Function-LUS", "H-Person-Function-Plot", "H-Person-Function-Tract", "Ph_Photos",
  "P-Person", "Table des erreurs", "C-Species", "F1_FaunaTraces", 
  "F3_HealthCausativeAgent", "F5_Silviculture"
  )


nfma_mdb <- purrr::map(list_table, function(x){
  
  tt <- Hmisc::mdb.get(path_mdb, tables = x) |> as_tibble()
  write_csv(tt, paste0("data/CSV/", x, ".csv"))
  tt
  
})

names(nfma_mdb) <- str_replace_all(list_table, "-| ", "_")

nfma_mdb

nfma_core <- nfma_mdb[c("F1_Tract", "F2_Plot", "F3_Trees", "F4_SubPlots", "F5_LUS", "C_SpeciesCommon", "C_SpeciesScientific")]
nfma_core

saveRDS(nfma_core, "data/nfma_core.rds")





