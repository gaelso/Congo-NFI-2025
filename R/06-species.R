

species_scientific
species_common

table(species_common$LanguageID)


spco <- species_common |>
  filter(SpeciesID > 100, SpeciesID < 1000, LanguageID >= 700) |>
  mutate(
    code = as.numeric(SpeciesID),
    vernacular = as.character(SpeciesCommonName),
    language = paste0("lg", LanguageID)
  ) |>
  select(code, vernacular, language) |>
  # group_by(code, language) |>
  group_by(code) |>
  summarise(vernacular = paste(vernacular, collapse = " / "), .groups = "drop") |>
  # pivot_wider(
  #   names_from = language,
  #   values_from = vernacular,
  #   values_fill = ""   # empty string instead of NA
  # ) |>
  distinct(code, .keep_all = T) |>
  arrange(code)
spco

spsc <- species_scientific |>
  filter(Species.ID < 1000) |>
  mutate(
    code = as.numeric(Species.ID),
    family = "",
    genus	= word(SpScientificName),
    scientific_name = as.character(SpScientificName),
    ) |>
  select(code, family, genus, scientific_name) |>
  distinct(code, .keep_all = T) |>
  arrange(code) |>
  bind_rows(
    list(code = c(9999, 9000), family = c("", ""), genus = c("Inconnu", "Absent de la liste"), scientific_name = c("Inconnu", "Absent de la liste"))
  ) |>
  left_join(spco, by = join_by(code)) |>
  mutate(across(all_of(setdiff(names(spco), "code")), ~ replace_na(.x, "")))


write_csv(spsc, "results/species.csv")

tt <- species_scientific |> filter(SpScientificName == "Terminalia superba")
tt2 <- species_common |> filter(SpeciesCommonName == "Limba")
