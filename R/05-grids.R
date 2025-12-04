
vec_start <- st_bbox(sf_gps_start)[c("xmin", "ymin")]

sf_grid75 <- st_make_grid(sf_country, cellsize = c(7.5/60, 7.5/60), what = "corners", offset = vec_start) |>
  st_intersection(sf_country)

sf_grid10 <- st_make_grid(sf_country, cellsize = c(10/60, 10/60), what = "corners", offset = vec_start) |>
  st_intersection(sf_country)

st_write(sf_grid75, "results/grid75.kml", append = F)
st_write(sf_grid10, "results/grid10.kml", append = F)

# ggplot() +
#   geom_sf(data = sf_country, fill = NA) +
#   geom_sf(data = sf_grid75)


## Get land use from CAFI ####
sf_grid75_tr <- st_transform(sf_grid75, crs(cafi_landuse))
sf_grid10_tr <- st_transform(sf_grid10, crs(cafi_landuse))
sf_grid15_nfma_tr <- sf_gps_start |>
  mutate(plot_no = ID.PLOT - trunc(ID.PLOT/10)*10) |>
  filter(plot_no == 1) |>
  st_transform(crs(cafi_landuse))
arrange(sf_grid15_nfma_tr, ID.PLOT)

grid75_lu <- terra::extract(cafi_landuse, vect(sf_grid75_tr)) |> 
  as_tibble() |>
  mutate(plot_id = row_number())

grid10_lu <- terra::extract(cafi_landuse, vect(sf_grid10_tr)) |> 
  as_tibble() |>
  mutate(plot_id = row_number())

grid15_lu <- terra::extract(cafi_landuse, vect(sf_grid15_nfma_tr)) |> 
  as_tibble() |>
  mutate(plot_id = row_number())

nrow(grid75_lu)
nrow(grid10_lu)
nrow(grid15_lu)


table(grid75_lu$CAFI_LC_2015_19_sinu)
table(grid10_lu$CAFI_LC_2015_19_sinu)
table(grid15_lu$CAFI_LC_2015_19_sinu)



