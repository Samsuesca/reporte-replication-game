# ═══════════════════════════════════════════════════════════════════════════════
# MAPAS LISA Y AUTOCORRELACIÓN ESPACIAL - Kumar & Liang (2024)
# ═══════════════════════════════════════════════════════════════════════════════
# Análisis de clustering espacial usando Local Moran's I
# ═══════════════════════════════════════════════════════════════════════════════

suppressPackageStartupMessages({
  library(sf)
  library(spdep)
  library(dplyr)
  library(ggplot2)
  library(haven)
  library(tidyr)
})

cat("📍 Análisis de Autocorrelación Espacial (LISA)\n\n")

setwd("~/Documents/Maestria/ReplicationGames/trabajo")

# ───────────────────────────────────────────────
# 1. Cargar datos
# ───────────────────────────────────────────────
us_states <- st_read("data/cb_2018_us_state_5m/cb_2018_us_state_5m.shp", quiet = TRUE) %>%
  mutate(statefips = as.numeric(STATEFP)) %>%
  filter(!STUSPS %in% c("AK", "HI", "PR", "VI", "GU", "MP", "AS"))

panel <- read_dta("data/state_year_panel_dataset.dta") %>%
  filter(year >= 1992 & year <= 2007)

us_panel <- us_states %>%
  left_join(panel, by = "statefips")

cat("✓ Datos cargados\n\n")

# ───────────────────────────────────────────────
# 2. Función para crear matriz de vecindad
# ───────────────────────────────────────────────
create_spatial_weights <- function(sf_data) {
  # Crear matriz de vecindad Queen (compartir borde o vértice)
  neighbors <- poly2nb(sf_data, queen = TRUE)

  # Convertir a pesos espaciales (row-standardized)
  weights <- nb2listw(neighbors, style = "W", zero.policy = TRUE)

  return(weights)
}

# ───────────────────────────────────────────────
# 3. Función para calcular LISA
# ───────────────────────────────────────────────
calculate_lisa <- function(data, var, period_filter, var_label) {

  cat(sprintf("📊 Calculando LISA para: %s - %s\n", var_label, period_filter))

  # Filtrar y promediar por periodo
  data_period <- data %>%
    filter(period == period_filter) %>%
    group_by(statefips, STUSPS, NAME, geometry) %>%
    summarise(
      value = mean(.data[[var]], na.rm = TRUE),
      .groups = "drop"
    ) %>%
    filter(!is.na(value)) %>%  # Eliminar NAs
    st_as_sf() %>%
    arrange(statefips)  # Importante: mismo orden que shapefile

  # Crear matriz de vecindad específica para este dataset
  weights <- create_spatial_weights(data_period)

  # Calcular Moran's I global
  moran_global <- moran.test(data_period$value, weights, zero.policy = TRUE)
  moran_i <- moran_global$estimate["Moran I statistic"]
  moran_p <- moran_global$p.value

  cat(sprintf("  Global Moran's I = %.4f (p = %.4f)\n", moran_i, moran_p))

  # Calcular Local Moran's I (LISA)
  lisa <- localmoran(data_period$value, weights, zero.policy = TRUE)

  # Agregar resultados al dataframe
  data_period <- data_period %>%
    mutate(
      lisa_i = lisa[, 1],           # Local Moran's I
      lisa_pval = lisa[, 5],         # p-value
      lisa_sig = lisa_pval < 0.05,   # Significativo al 5%

      # Clasificar en cuadrantes
      value_std = scale(value)[,1],  # Estandarizar
      lag_value = lag.listw(weights, value, zero.policy = TRUE),
      lag_std = scale(lag_value)[,1],

      # Clasificación LISA
      lisa_class = case_when(
        !lisa_sig ~ "No significativo",
        value_std > 0 & lag_std > 0 ~ "High-High (HH)",
        value_std < 0 & lag_std < 0 ~ "Low-Low (LL)",
        value_std > 0 & lag_std < 0 ~ "High-Low (HL)",
        value_std < 0 & lag_std > 0 ~ "Low-High (LH)",
        TRUE ~ "No significativo"
      ),

      # Factor ordenado para mapas
      lisa_class = factor(
        lisa_class,
        levels = c("High-High (HH)", "Low-Low (LL)",
                   "High-Low (HL)", "Low-High (LH)",
                   "No significativo")
      )
    )

  cat(sprintf("  ✓ LISA calculado. Estados significativos: %d/%d\n\n",
              sum(data_period$lisa_sig), nrow(data_period)))

  return(list(
    data = data_period,
    moran_i = moran_i,
    moran_p = moran_p
  ))
}

# ───────────────────────────────────────────────
# 4. Función para crear mapa LISA
# ───────────────────────────────────────────────
plot_lisa_map <- function(lisa_results, title, subtitle) {

  data <- lisa_results$data
  moran_i <- lisa_results$moran_i
  moran_p <- lisa_results$moran_p

  # Paleta de colores LISA estándar
  lisa_colors <- c(
    "High-High (HH)" = "#d7191c",      # Rojo (hot spots)
    "Low-Low (LL)" = "#2c7bb6",        # Azul (cold spots)
    "High-Low (HL)" = "#fdae61",       # Naranja claro (outliers altos)
    "Low-High (LH)" = "#abd9e9",       # Azul claro (outliers bajos)
    "No significativo" = "#f0f0f0"     # Gris claro
  )

  p <- ggplot(data) +
    geom_sf(aes(fill = lisa_class), color = "white", size = 0.3) +

    # Resaltar Texas
    geom_sf(data = data %>% filter(STUSPS == "TX"),
            aes(fill = lisa_class), color = "black", size = 1.2) +

    scale_fill_manual(
      values = lisa_colors,
      name = "Clasificación LISA",
      drop = FALSE
    ) +

    labs(
      title = title,
      subtitle = subtitle,
      caption = sprintf(
        "Moran's I = %.4f (p = %.4f) | Matriz de vecindad Queen | α = 0.05\nTexas resaltado en negro",
        moran_i, moran_p
      )
    ) +

    theme_void() +
    theme(
      plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
      plot.subtitle = element_text(size = 12, hjust = 0.5, color = "gray40"),
      plot.caption = element_text(size = 9, hjust = 0, color = "gray50"),
      legend.position = "bottom",
      legend.title = element_text(size = 10, face = "bold"),
      legend.text = element_text(size = 9),
      legend.key.height = unit(0.8, "cm"),
      legend.key.width = unit(0.8, "cm")
    ) +
    guides(fill = guide_legend(nrow = 1))

  return(p)
}

# ───────────────────────────────────────────────
# 5. Crear periodos en el panel
# ───────────────────────────────────────────────
us_panel <- us_panel %>%
  mutate(
    period = case_when(
      year < 1998 ~ "Pre-HEL (1992-1997)",
      year >= 1998 & year < 2004 ~ "Post-HEL (1998-2003)",
      year >= 2004 ~ "Post-HELOC (2004-2007)"
    )
  )

# ───────────────────────────────────────────────
# 6. GENERAR MAPAS LISA PARA LFPR
# ───────────────────────────────────────────────
cat(rep("═", 60), "\n", sep = "")
cat("GENERANDO MAPAS LISA\n")
cat(rep("═", 60), "\n\n", sep = "")

# LISA 1: LFPR Pre-tratamiento
lisa_lfpr_pre <- calculate_lisa(
  data = us_panel,
  var = "lfpr",
  period_filter = "Pre-HEL (1992-1997)",
  var_label = "LFPR"
)

p_lisa_pre <- plot_lisa_map(
  lisa_results = lisa_lfpr_pre,
  title = "LISA: Labor Force Participation Rate - Pre-Tratamiento",
  subtitle = "Clusters espaciales 1992-1997 | Antes de reforma en Texas"
)

ggsave(
  "results/maps/static/lisa_lfpr_pre.png",
  p_lisa_pre,
  width = 12, height = 8, dpi = 300, bg = "white"
)

# LISA 2: LFPR Post-HEL
lisa_lfpr_post1 <- calculate_lisa(
  data = us_panel,
  var = "lfpr",
  period_filter = "Post-HEL (1998-2003)",
  var_label = "LFPR"
)

p_lisa_post1 <- plot_lisa_map(
  lisa_results = lisa_lfpr_post1,
  title = "LISA: Labor Force Participation Rate - Post-HEL",
  subtitle = "Clusters espaciales 1998-2003 | Después de legalización HEL"
)

ggsave(
  "results/maps/static/lisa_lfpr_post_hel.png",
  p_lisa_post1,
  width = 12, height = 8, dpi = 300, bg = "white"
)

# LISA 3: LFPR Post-HELOC
lisa_lfpr_post2 <- calculate_lisa(
  data = us_panel,
  var = "lfpr",
  period_filter = "Post-HELOC (2004-2007)",
  var_label = "LFPR"
)

p_lisa_post2 <- plot_lisa_map(
  lisa_results = lisa_lfpr_post2,
  title = "LISA: Labor Force Participation Rate - Post-HELOC",
  subtitle = "Clusters espaciales 2004-2007 | Después de legalización HELOC"
)

ggsave(
  "results/maps/static/lisa_lfpr_post_heloc.png",
  p_lisa_post2,
  width = 12, height = 8, dpi = 300, bg = "white"
)

# ───────────────────────────────────────────────
# 7. MAPAS LISA PARA HOUSE PRICES
# ───────────────────────────────────────────────
cat("\n🏠 Mapas LISA para House Prices\n\n")

# Calcular HPI
us_panel <- us_panel %>%
  mutate(hpi = exp(lnhpifhfa))

# LISA HPI Pre
lisa_hpi_pre <- calculate_lisa(
  data = us_panel,
  var = "hpi",
  period_filter = "Pre-HEL (1992-1997)",
  var_label = "House Price Index"
)

p_lisa_hpi_pre <- plot_lisa_map(
  lisa_results = lisa_hpi_pre,
  title = "LISA: House Price Index - Pre-Tratamiento",
  subtitle = "Clusters espaciales 1992-1997 | Precios de vivienda antes de reformas"
)

ggsave(
  "results/maps/static/lisa_hpi_pre.png",
  p_lisa_hpi_pre,
  width = 12, height = 8, dpi = 300, bg = "white"
)

# LISA HPI Post
lisa_hpi_post <- calculate_lisa(
  data = us_panel,
  var = "hpi",
  period_filter = "Post-HELOC (2004-2007)",
  var_label = "House Price Index"
)

p_lisa_hpi_post <- plot_lisa_map(
  lisa_results = lisa_hpi_post,
  title = "LISA: House Price Index - Post-HELOC",
  subtitle = "Clusters espaciales 2004-2007 | Boom inmobiliario pre-crisis"
)

ggsave(
  "results/maps/static/lisa_hpi_post.png",
  p_lisa_hpi_post,
  width = 12, height = 8, dpi = 300, bg = "white"
)

# ───────────────────────────────────────────────
# 8. MAPA LISA DE CAMBIOS
# ───────────────────────────────────────────────
cat("\n📈 Mapa LISA de Cambios en LFPR\n\n")

# Calcular cambios
lfpr_changes <- us_panel %>%
  filter(!is.na(lfpr)) %>%  # Filtrar NAs
  mutate(period_binary = if_else(year < 1998, "pre", "post")) %>%
  st_drop_geometry() %>%
  group_by(statefips, STUSPS, NAME, period_binary) %>%
  summarise(lfpr_avg = mean(lfpr, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(
    names_from = period_binary,
    values_from = lfpr_avg,
    id_cols = c(statefips, STUSPS, NAME)
  ) %>%
  mutate(lfpr_change = post - pre) %>%
  filter(!is.na(lfpr_change)) %>%  # Filtrar cambios NA
  left_join(us_states %>% select(statefips, geometry), by = "statefips") %>%
  st_as_sf() %>%
  arrange(statefips)

# Calcular LISA para cambios
cat("📊 Calculando LISA para: Cambios en LFPR\n")

# Crear matriz de vecindad para este dataset
weights_change <- create_spatial_weights(lfpr_changes)

moran_change <- moran.test(lfpr_changes$lfpr_change, weights_change, zero.policy = TRUE)
moran_i_change <- moran_change$estimate["Moran I statistic"]
moran_p_change <- moran_change$p.value

cat(sprintf("  Global Moran's I = %.4f (p = %.4f)\n", moran_i_change, moran_p_change))

lisa_change <- localmoran(lfpr_changes$lfpr_change, weights_change, zero.policy = TRUE)

lfpr_changes <- lfpr_changes %>%
  mutate(
    lisa_i = lisa_change[, 1],
    lisa_pval = lisa_change[, 5],
    lisa_sig = lisa_pval < 0.05,

    value_std = scale(lfpr_change)[,1],
    lag_value = lag.listw(weights_change, lfpr_change, zero.policy = TRUE),
    lag_std = scale(lag_value)[,1],

    lisa_class = case_when(
      !lisa_sig ~ "No significativo",
      value_std > 0 & lag_std > 0 ~ "High-High (HH)",
      value_std < 0 & lag_std < 0 ~ "Low-Low (LL)",
      value_std > 0 & lag_std < 0 ~ "High-Low (HL)",
      value_std < 0 & lag_std > 0 ~ "Low-High (LH)",
      TRUE ~ "No significativo"
    ),

    lisa_class = factor(
      lisa_class,
      levels = c("High-High (HH)", "Low-Low (LL)",
                 "High-Low (HL)", "Low-High (LH)",
                 "No significativo")
    )
  )

cat(sprintf("  ✓ LISA calculado. Estados significativos: %d/%d\n\n",
            sum(lfpr_changes$lisa_sig), nrow(lfpr_changes)))

# Crear mapa
lisa_colors <- c(
  "High-High (HH)" = "#d7191c",
  "Low-Low (LL)" = "#2c7bb6",
  "High-Low (HL)" = "#fdae61",
  "Low-High (LH)" = "#abd9e9",
  "No significativo" = "#f0f0f0"
)

p_lisa_change <- ggplot(lfpr_changes) +
  geom_sf(aes(fill = lisa_class), color = "white", size = 0.3) +
  geom_sf(data = lfpr_changes %>% filter(STUSPS == "TX"),
          aes(fill = lisa_class), color = "black", size = 1.2) +
  scale_fill_manual(
    values = lisa_colors,
    name = "Clasificación LISA",
    drop = FALSE
  ) +
  labs(
    title = "LISA: Cambio en LFPR (Pre vs Post)",
    subtitle = "Clusters de cambios 1992-1997 → 1998-2007 | ¿Hay spillovers espaciales?",
    caption = sprintf(
      "Moran's I = %.4f (p = %.4f) | HH = Caídas agrupadas | LL = Aumentos agrupados\nTexas resaltado en negro",
      moran_i_change, moran_p_change
    )
  ) +
  theme_void() +
  theme(
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
    plot.subtitle = element_text(size = 12, hjust = 0.5, color = "gray40"),
    plot.caption = element_text(size = 9, hjust = 0, color = "gray50"),
    legend.position = "bottom",
    legend.title = element_text(size = 10, face = "bold"),
    legend.text = element_text(size = 9),
    legend.key.height = unit(0.8, "cm"),
    legend.key.width = unit(0.8, "cm")
  ) +
  guides(fill = guide_legend(nrow = 1))

ggsave(
  "results/maps/static/lisa_lfpr_change.png",
  p_lisa_change,
  width = 12, height = 8, dpi = 300, bg = "white"
)

# ───────────────────────────────────────────────
# 9. Tabla resumen de Moran's I
# ───────────────────────────────────────────────
cat("\n", rep("═", 60), "\n", sep = "")
cat("RESUMEN: AUTOCORRELACIÓN ESPACIAL (MORAN'S I)\n")
cat(rep("═", 60), "\n\n", sep = "")

summary_table <- data.frame(
  Variable = c(
    "LFPR Pre-HEL (1992-1997)",
    "LFPR Post-HEL (1998-2003)",
    "LFPR Post-HELOC (2004-2007)",
    "House Prices Pre-HEL (1992-1997)",
    "House Prices Post-HELOC (2004-2007)",
    "Cambio en LFPR (Pre→Post)"
  ),
  Moran_I = c(
    lisa_lfpr_pre$moran_i,
    lisa_lfpr_post1$moran_i,
    lisa_lfpr_post2$moran_i,
    lisa_hpi_pre$moran_i,
    lisa_hpi_post$moran_i,
    moran_i_change
  ),
  P_value = c(
    lisa_lfpr_pre$moran_p,
    lisa_lfpr_post1$moran_p,
    lisa_lfpr_post2$moran_p,
    lisa_hpi_pre$moran_p,
    lisa_hpi_post$moran_p,
    moran_p_change
  ),
  Significativo = c(
    lisa_lfpr_pre$moran_p < 0.05,
    lisa_lfpr_post1$moran_p < 0.05,
    lisa_lfpr_post2$moran_p < 0.05,
    lisa_hpi_pre$moran_p < 0.05,
    lisa_hpi_post$moran_p < 0.05,
    moran_p_change < 0.05
  )
)

print(summary_table)

# Guardar tabla
write.csv(
  summary_table,
  "results/maps/moran_summary.csv",
  row.names = FALSE
)

cat("\n✓ Tabla guardada: results/maps/moran_summary.csv\n")

# ───────────────────────────────────────────────
# 10. Resumen final
# ───────────────────────────────────────────────
cat("\n", rep("═", 60), "\n", sep = "")
cat("✅ ANÁLISIS LISA COMPLETADO\n")
cat(rep("═", 60), "\n\n", sep = "")

cat("📁 Archivos generados:\n")
cat("   • lisa_lfpr_pre.png\n")
cat("   • lisa_lfpr_post_hel.png\n")
cat("   • lisa_lfpr_post_heloc.png\n")
cat("   • lisa_hpi_pre.png\n")
cat("   • lisa_hpi_post.png\n")
cat("   • lisa_lfpr_change.png\n")
cat("   • moran_summary.csv\n\n")

cat("📊 Interpretación:\n")
cat("   • HH (rojo) = Hot spots: valores altos rodeados de valores altos\n")
cat("   • LL (azul) = Cold spots: valores bajos rodeados de valores bajos\n")
cat("   • HL (naranja) = Outliers: valores altos en área de valores bajos\n")
cat("   • LH (celeste) = Outliers: valores bajos en área de valores altos\n\n")

cat("🎉 Proceso completado!\n")
