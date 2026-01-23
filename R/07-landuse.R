
cafi_landuse

sf_country_tr <- sf_country |> st_transform(crs(cafi_landuse))

cafi_cog1 <- terra::crop(cafi_landuse, sf_country_tr)
cafi_cog  <- terra::mask(cafi_cog1, sf_country_tr)

ggplot() +
  geom_spatraster(data = cafi_cog)


