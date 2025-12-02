

plot_gps_start <- plot_init |> select(ID.PLOT, y = X39c.PlotStartingPointY, x = X39d.PlotStartingPointX) 
plot_gps_end   <- plot_init |> select(ID.PLOT, y = X39g.PlotEndY, x = X39h.PlotEndX)
plot_gps_mid   <- plot_init |> select(ID.PLOT, y = X40c.PlotMarkerY, x = X40d.PlotMarkerX)

length(unique(plot_init$ID.PLOT))
dim(plot_init)
## EPSG 
## 33N: 32633
## 33S: 32733
## 34N: 32634
## 32S: 32732

vec_epsg <- c(32633, 32733, 32634, 32732)

convert_latlong <- function(.df, .epsg){
  
  .df  |> 
    filter(!is.na(x), !is.na(y)) |>
    st_as_sf(coords = c("x", "y"), crs = .epsg) |>
    st_transform(4326) %>%
    mutate(lon = st_coordinates(.)[,1], lat = st_coordinates(.)[,2]) |>
    filter(lat >= -6, lat <= 4, lon >= 11, lon <= 19)
  
}


sf_gps_start <- map(vec_epsg, function(x){
  convert_latlong(plot_gps_start, x)
}) |> 
  bind_rows() |>
  st_intersection(st_buffer(sf_country, 10000)) |>
  mutate(position = "start")
sf_gps_start 

sf_gps_end <- map(vec_epsg, function(x){
  convert_latlong(plot_gps_end, x)
}) |> 
  bind_rows() |>
  st_intersection(st_buffer(sf_country, 10000)) |>
  mutate(position = "end")
sf_gps_end 

sf_gps_mid <- map(vec_epsg, function(x){
  convert_latlong(plot_gps_mid, x)
}) |> 
  bind_rows() |>
  st_intersection(st_buffer(sf_country, 10000)) |>
  mutate(position = "mid")
sf_gps_mid


ggplot() +
  geom_sf(data = sf_country, fill = NA) +
  geom_sf(data = sf_gps_mid) +
  geom_sf(data = st_buffer(sf_country, 10000), fill = NA)


sf_gps_all <- bind_rows(sf_gps_start, sf_gps_mid, sf_gps_end)

st_write(sf_gps_all, "results/plot_gps.kml", append = F)
