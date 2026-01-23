
vec_start <- st_bbox(sf_gps_start)[c("xmin", "ymin")]

sf_grid0375 <- st_make_grid(sf_country, cellsize = c(3.75/60, 3.75/60), what = "corners", offset = vec_start) |>
  st_intersection(sf_country)

sf_grid05 <- st_make_grid(sf_country, cellsize = c(5/60, 5/60), what = "corners", offset = vec_start) |>
  st_intersection(sf_country)

sf_grid075 <- st_make_grid(sf_country, cellsize = c(7.5/60, 7.5/60), what = "corners", offset = vec_start) |>
  st_intersection(sf_country)

sf_grid10 <- st_make_grid(sf_country, cellsize = c(10/60, 10/60), what = "corners", offset = vec_start) |>
  st_intersection(sf_country)

st_write(sf_grid0375, "results/grid0375.kml", append = F)
st_write(sf_grid05, "results/grid05.kml", append = F)
st_write(sf_grid075, "results/grid075.kml", append = F)
st_write(sf_grid10, "results/grid10.kml", append = F)

# ggplot() +
#   geom_sf(data = sf_country, fill = NA) +
#   geom_sf(data = sf_grid75)


## Get land use from CAFI ####
sf_grid0375_tr <- st_transform(sf_grid0375, crs(cafi_landuse))
sf_grid05_tr   <- st_transform(sf_grid05, crs(cafi_landuse))
sf_grid075_tr  <- st_transform(sf_grid075, crs(cafi_landuse))
sf_grid10_tr   <- st_transform(sf_grid10, crs(cafi_landuse))


sf_grid15_nfma_tr <- sf_gps_start |>
  mutate(plot_no = ID.PLOT - trunc(ID.PLOT/10)*10) |>
  filter(plot_no == 1) |>
  st_transform(crs(cafi_landuse))
arrange(sf_grid15_nfma_tr, ID.PLOT)



grid075_lu <- terra::extract(cafi_landuse, vect(sf_grid75_tr)) |> 
  as_tibble() |>
  mutate(plot_id = row_number())

grid10_lu <- terra::extract(cafi_landuse, vect(sf_grid10_tr)) |> 
  as_tibble() |>
  mutate(plot_id = row_number()) |>
  left_join(cafi_lucode, by = join_by(CAFI_LC_2015_19_sinu == lu_id))

grid15_lu <- terra::extract(cafi_landuse, vect(sf_grid15_nfma_tr)) |> 
  as_tibble() |>
  mutate(plot_id = row_number()) |>
  left_join(cafi_lucode, by = join_by(CAFI_LC_2015_19_sinu == lu_id))


nrow(grid75_lu)
nrow(grid10_lu)
nrow(grid15_lu)


table(grid75_lu$CAFI_LC_2015_19_sinu)
table(grid10_lu$CAFI_LC_2015_19_sinu)
table(grid15_lu$CAFI_LC_2015_19_sinu)


table(grid10_lu$lu_name)
table(grid15_lu$lu_name)

sf_grid10_lu <- sf_grid10 |> 
  st_as_sf() |>
  mutate(plot_id = row_number()) |>
  left_join(grid10_lu, by = join_by(plot_id)) |>
  rename(lu_id = CAFI_LC_2015_19_sinu)


sf_grid10_lu |>
  filter(lu_id <= 10) |>
  ggplot() +
  geom_sf(aes(colour = lu_name)) +
  scale_colour_viridis_d()

ggplot() +
  geom_spatraster(data = cafi_cog, aes(fill = CAFI_LC_2015_19_sinu)) +
  coord_sf(ylim = c(-5, -3.5), xlim = c(11, 12.5), crs = 4326)


cafi_cog3 <- cafi_cog
levels(cafi_cog3) <- cafi_lucode

ggplot() +
  geom_spatraster(data = cafi_landuse) +
  geom_sf(data = sf_country, fill = NA, size = 2 ) +
  coord_sf(ylim = c(-5, -3.5), xlim = c(11, 12.5), crs = 4326)

summary(cafi_cog)
freq(cafi_cog)

file_path <- system.file("extdata/cyl_temp.tif", package = "tidyterra")
temp_rast <- rast(file_path)
