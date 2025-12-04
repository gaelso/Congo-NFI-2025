plot_init


plot <- plot_init |>
  mutate(
    temps_marche = X34j.ArrivingPlotTime - X34i.LeavingRoadTime,
    temps_marche = if_else(temps_marche < 0 , -temps_marche, temps_marche)
    )

summary(plot$temps_marche)
