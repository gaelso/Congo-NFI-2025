use_package <- function(.pkg_name) {
  pkg_name <- as.character(substitute(.pkg_name))
  if (!require(pkg_name, character.only = T,  quietly = TRUE)) install.packages(pkg_name, dep =TRUE)
  library(pkg_name, character.only = T, quietly = TRUE)
}

use_package(Hmisc)
use_package(tidyverse)
use_package(ggrepel)
use_package(sf)
use_package(terra)
use_package(writexl)
use_package(tmap)
use_package(tidyterra)

## Default theme for ggplot
theme_set(theme_bw())
