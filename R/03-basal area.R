
summary(tree_init)

##
## TREE ####
##

tree <- tree_init |>
  mutate(
    sp_id = paste0(ID.PLOT, X4.LUSNo),
    tract_id = trunc(ID.PLOT/10),
    plot_no = ID.PLOT - tract_id * 10
  ) |>
  select(
    sp_id, tract_id, plot_no,
    plot_id = ID.PLOT,
    lus_no = X4.LUSNo,
    tree_no = X55.TreeNo,
    tree_dbh = X58.Dbh,
    tree_species_id = X56.Species, 
    tree_stump = X55b.Stump,
    tree_health = X64.HealthState,
    tree_quality = X63.StemQuality
    ) |>
  mutate(
    tree_basal_area = round((tree_dbh/200)^2*pi, 2),
    tree_dbhclass = round(tree_dbh / 5, 0) * 5,
  ) |>
  filter(tree_dbh > 0)

ph2_sp_ba <- tree |> group_by(tract_id, sp_id, plot_no, lus_no) |>
  summarise(
    sp_dens = n(),
    sp_ba = sum(tree_basal_area), 
    .groups = "drop"
    )

ph2_sp_dbhclass <- tree |> group_by(tract_id, sp_id, plot_no, lus_no, tree_dbhclass) |>
  summarise(
    sp_dens = n(),
    .groups = "drop"
  )


##
## LUS ####
##

lus <- lus_init |>
  mutate(tract_id = trunc(ID.PLOT/10), plot_no = ID.PLOT - tract_id*10) |>
  select(
    tract_id, plot_no,
    lus_no = X4.LUSNo,
    lus_width = X81a.SubPlotWidth,
    lus_length = X81b.SubPlotLenght,
    lu_code = X80.LandUse
  ) |>
  mutate(
    sp_id = paste0(tract_id, plot_no, lus_no),
    sp_area = lus_width * lus_length /10^4,
    lu_code = as.numeric(lu_code)
  ) |>
  arrange(sp_id)


tract_lu <- lus |> 
  group_by(tract_id, lu_code) |>
  summarise(lu_area = sum(sp_area), .groups = "drop")

summary(tract_lu)

tract_lu_unique <- tract_lu |> filter(lu_area == 2)

# tract_lu_unique |> summarise(count = n(), .by = tract_id) |>
#   filter(count > 1)

tract_lu_max <- tract_lu |>
  filter(lu_area < 2) |>
  summarise(lu_area = max(lu_area), .by = tract_id) |>
  mutate(note = "max")
  
tract_lu_max2 <- tract_lu |>
  left_join(tract_lu_max, by = join_by(tract_id, lu_area)) |>
  filter(note == "max") |>
  select(-note)

tract_lu_max3 <- tract_lu_max2 |>
  summarise(count = n(), .by = tract_id)

table(tract_lu_max3$count)

vec_solved <- tract_lu_max3 |> filter(count == 1) |> pull(tract_id)
tract_lu_max_solved <- tract_lu_max2 |> filter(tract_id %in% vec_solved)

tract_lu_min <- tract_lu_max2 |> 
  filter(!(tract_id %in% vec_solved)) |>
  summarise(lu_min = min(lu_code), .by = tract_id) |>
  mutate(note = "min")

tract_lu_min2 <- tract_lu_max2 |>
  filter(!(tract_id %in% vec_solved)) |>
  left_join(tract_lu_min, by = join_by(tract_id, lu_code == lu_min)) |>
  filter(note == "min") |>
  select(-note)

ph1_data <- bind_rows(tract_lu_unique, tract_lu_max_solved, tract_lu_min2) |>
  arrange(tract_id) |>
  mutate(subpop = 1, stratum = 1) |>
  select(plot_id = tract_id, subpop, stratum, lu_code)

##
## FINALISE PH2 ####
##

sort(unique(lus$lu_code))

ph2_subplot <- lus |> 
  left_join(ph2_sp_ba, by = join_by(tract_id, plot_no, lus_no, sp_id)) |>
  left_join(lu_codes, by = join_by(lu_code)) |>
  mutate(
    subpop = 1, 
    stratum = 1,
    sp_dens = if_else(is.na(sp_dens), 0, sp_dens),
    sp_ba   = if_else(is.na(sp_ba), 0, sp_ba),
    access = if_else(lu_code < 300000 & sp_dens == 0, FALSE, TRUE),
    
    ) |>
  select(plot_id = tract_id, subpop, stratum, lu_code, sp_id, sp_area, access, tree_density = sp_dens, tree_ba = sp_ba)

summary(ph2_subplot$tree_ba)
summary(ph2_subplot$tree_density)

##
## RUN AGGREGATION FUNCTION ####
##

## For overall total
ph1 <- ph1_data |> mutate(lu_code = 1)
ph2 <- ph2_subplot |> mutate(lu_code = 1)
prefix <- "Combined"

## For Land use based results
ph1 <- ph1_data
ph2 <- ph2_subplot
prefix <- "LU"


## Run function ####
# res <- nfi_aggregate3(
#   .ph1_df = ph1, 
#   .ph2_sp = ph2, 
#   .class_d = lu_code, 
#   .attr_y = tree_density, 
#   .attr_x = sp_area, 
#   .aoi_area = 3420000
#   )


res <- map(c("tree_density", "tree_ba"), function(x){
  
  nfi_aggregate3(
    .ph1_df = ph1, 
    .ph2_sp = ph2, 
    .class_d = lu_code, 
    .attr_y = !!sym(x), 
    .attr_x = sp_area, 
    .aoi_area = 34200000
  )
  
}) |> list_flatten()


##
## COMBINE RESULTS ####
##

## + Combine pools for each table execpt plot level ####

tab_names <- unique(names(res))
tab_names2 <- tab_names[!tab_names %in% "plot"]

res_list <- map(tab_names2, function(x){
  res[str_detect(names(res), x)] |> list_rbind()
})

names(res_list) <- tab_names2


## + Combine plot summary data for all pools as wide table ####
## Plot data need pivot_wider()

plot_summary <- res[str_detect(names(res), "plot")] |>
  list_rbind() |>
  pivot_wider(names_from = attr, names_prefix = "yid_", values_from = yid)



## + Make XLSX table ####
res_list$plot_summary <- plot_summary
res_list$ph1_data     <- ph1_data
res_list$ph2_subplot  <- ph2_subplot

res_list <- res_list[c("ph1_data", "ph2_subplot", "plot_summary", tab_names2)]

writexl::write_xlsx(res_list, file.path("results", paste0(prefix, "-ba-dens-V2-", Sys.Date(),".xlsx")))


##
## Densité ####
##

# ph2_sp_dbhclass |> 
#   left_join()
#   
#   summarise(dens = sum(sp_dens), .by = tree_dbhclass)


