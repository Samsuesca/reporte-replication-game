# ═══════════════════════════════════════════════════════════════════════════════
# SYNTHETIC CONTROL CON RESTRICCIONES ESPACIALES - Kumar & Liang (2024)
# ═══════════════════════════════════════════════════════════════════════════════
# Extensión metodológica: SC estándar vs SC con información espacial
# Autores: Abadie et al. (2010, 2015) + extensión espacial
# ═══════════════════════════════════════════════════════════════════════════════

suppressPackageStartupMessages({
  library(tidyverse)
  library(Synth)
  library(sf)
  library(haven)
  library(geosphere)
  library(ggplot2)
  library(patchwork)
})

cat("🔬 Synthetic Control con Restricciones Espaciales\n\n")

setwd("~/Documents/Maestria/ReplicationGames/trabajo")

# Crear directorio de salida
dir.create("results/synthetic_control", showWarnings = FALSE, recursive = TRUE)

# ───────────────────────────────────────────────
# 1. Cargar datos y calcular distancias
# ───────────────────────────────────────────────
cat("📊 Cargando datos y calculando distancias geográficas...\n")

# Cargar shapefile
us_states <- st_read("data/cb_2018_us_state_5m/cb_2018_us_state_5m.shp", quiet = TRUE) %>%
  mutate(statefips = as.numeric(STATEFP)) %>%
  filter(!STUSPS %in% c("AK", "HI", "PR", "VI", "GU", "MP", "AS"))

# Calcular centroides
centroids <- us_states %>%
  st_centroid() %>%
  mutate(
    lon = st_coordinates(.)[,1],
    lat = st_coordinates(.)[,2]
  ) %>%
  st_drop_geometry() %>%
  select(statefips, STUSPS, NAME, lon, lat)

# Encontrar Texas
texas_centroid <- centroids %>% filter(STUSPS == "TX")

cat(sprintf("  ✓ Texas centroide: (%.2f, %.2f)\n",
            texas_centroid$lon, texas_centroid$lat))

# Calcular distancias a Texas (en km)
centroids <- centroids %>%
  mutate(
    distance_to_tx_km = distHaversine(
      cbind(lon, lat),
      c(texas_centroid$lon, texas_centroid$lat)
    ) / 1000  # convertir metros a km
  )

cat(sprintf("  ✓ Distancias calculadas. Rango: %.0f - %.0f km\n",
            min(centroids$distance_to_tx_km[centroids$STUSPS != "TX"]),
            max(centroids$distance_to_tx_km[centroids$STUSPS != "TX"])))

# ───────────────────────────────────────────────
# 2. Preparar datos para Synth
# ───────────────────────────────────────────────
cat("\n📦 Preparando datos para Synthetic Control...\n")

# Cargar panel
panel <- read_dta("data/state_year_panel_dataset.dta") %>%
  filter(year >= 1992 & year <= 2007) %>%
  mutate(
    texas = as.numeric(texas),
    state_id = as.numeric(statefips)
  ) %>%
  # Agregar distancia a Texas y nombre de estado
  left_join(centroids %>% select(statefips, NAME, distance_to_tx_km),
            by = "statefips") %>%
  rename(state_name = NAME) %>%
  # Asegurar que no hay NAs en state_name
  filter(!is.na(state_name)) %>%
  # Convertir state_name a character si no lo es
  mutate(state_name = as.character(state_name))

# Variables para matching
predictors <- c("lnrahem", "lnhpifhfa", "ownhome", "sttaxr", "beapop")

# Promedios pre-tratamiento por estado
pre_treatment_means <- panel %>%
  filter(year < 1998) %>%
  group_by(state_id, statefips, distance_to_tx_km) %>%
  summarise(
    lfpr_pre = mean(lfpr, na.rm = TRUE),
    across(all_of(predictors), ~mean(., na.rm = TRUE)),
    .groups = "drop"
  )

cat(sprintf("  ✓ Panel preparado: %d estados, %d años\n",
            length(unique(panel$state_id)),
            length(unique(panel$year))))

# ───────────────────────────────────────────────
# 3. FUNCIÓN: Synthetic Control con restricción espacial
# ───────────────────────────────────────────────
run_synth_spatial <- function(data, max_distance_km = NULL, label = "SC Estándar") {

  cat(sprintf("\n🔧 Estimando: %s\n", label))

  # Filtrar pool de donantes por distancia si se especifica
  if (!is.null(max_distance_km)) {
    donor_pool <- data %>%
      filter(distance_to_tx_km <= max_distance_km | texas == 1) %>%
      pull(state_id) %>%
      unique()

    n_donors <- length(donor_pool) - 1  # -1 porque Texas está incluido
    cat(sprintf("  • Pool de donantes: %d estados (distancia ≤ %d km)\n",
                n_donors, max_distance_km))

    data_filtered <- data %>% filter(state_id %in% donor_pool)
  } else {
    data_filtered <- data
    n_donors <- length(unique(data$state_id[data$texas == 0]))
    cat(sprintf("  • Pool de donantes: %d estados (todos)\n", n_donors))
  }

  # Preparar datos para Synth
  dataprep_out <- dataprep(
    foo = as.data.frame(data_filtered),
    predictors = predictors,
    predictors.op = "mean",
    time.predictors.prior = 1992:1997,
    dependent = "lfpr",
    unit.variable = "state_id",
    unit.names.variable = "state_name",
    time.variable = "year",
    treatment.identifier = unique(data_filtered$state_id[data_filtered$texas == 1]),
    controls.identifier = unique(data_filtered$state_id[data_filtered$texas == 0]),
    time.optimize.ssr = 1992:1997,
    time.plot = 1992:2007
  )

  # Estimar SC
  synth_out <- synth(dataprep_out, optimxmethod = "BFGS")

  # Extraer resultados
  synth_tables <- synth.tab(dataprep.res = dataprep_out, synth.res = synth_out)

  # Obtener pesos de estados
  weights <- data.frame(
    state_id = as.numeric(rownames(synth_out$solution.w)),
    weight = as.numeric(synth_out$solution.w)
  ) %>%
    left_join(centroids %>% select(statefips, STUSPS, NAME, distance_to_tx_km),
              by = c("state_id" = "statefips")) %>%
    filter(weight > 0.001) %>%  # Solo pesos > 0.1%
    arrange(desc(weight))

  # Calcular RMSPE pre-tratamiento
  gaps <- dataprep_out$Y1plot - (dataprep_out$Y0plot %*% synth_out$solution.w)
  rmspe_pre <- sqrt(mean(gaps[1:6]^2))  # 1992-1997

  # Calcular ATT post-tratamiento
  att_post <- mean(gaps[7:16])  # 1998-2007

  cat(sprintf("  ✓ RMSPE pre-tratamiento: %.4f\n", rmspe_pre))
  cat(sprintf("  ✓ ATT post-tratamiento: %.4f pp\n", att_post))
  cat(sprintf("  ✓ Número de estados con peso > 0.1%%: %d\n", nrow(weights)))

  return(list(
    dataprep = dataprep_out,
    synth = synth_out,
    tables = synth_tables,
    weights = weights,
    rmspe_pre = rmspe_pre,
    att_post = att_post,
    label = label,
    max_distance = max_distance_km,
    gaps = gaps
  ))
}

# ───────────────────────────────────────────────
# 4. ESTIMAR VARIANTES DE SYNTHETIC CONTROL
# ───────────────────────────────────────────────
cat("\n", rep("═", 70), "\n", sep = "")
cat("ESTIMANDO SYNTHETIC CONTROL - VARIANTES ESPACIALES\n")
cat(rep("═", 70), "\n", sep = "")

# SC 1: Estándar (baseline)
sc_standard <- run_synth_spatial(
  data = panel,
  max_distance_km = NULL,
  label = "SC Estándar (Baseline)"
)

# SC 2: Solo estados cercanos (< 1500 km)
sc_close_1500 <- run_synth_spatial(
  data = panel,
  max_distance_km = 1500,
  label = "SC Espacial (< 1500 km)"
)

# SC 3: Estados regionales (< 2500 km)
sc_regional_2500 <- run_synth_spatial(
  data = panel,
  max_distance_km = 2500,
  label = "SC Espacial (< 2500 km)"
)

# ───────────────────────────────────────────────
# 5. COMPARAR RESULTADOS
# ───────────────────────────────────────────────
cat("\n", rep("═", 70), "\n", sep = "")
cat("TABLA COMPARATIVA DE RESULTADOS\n")
cat(rep("═", 70), "\n\n", sep = "")

comparison_table <- data.frame(
  Metodo = c(
    "SC Estándar",
    "SC < 1500 km",
    "SC < 2500 km"
  ),
  N_Donantes = c(
    nrow(sc_standard$weights),
    nrow(sc_close_1500$weights),
    nrow(sc_regional_2500$weights)
  ),
  RMSPE_Pre = c(
    sc_standard$rmspe_pre,
    sc_close_1500$rmspe_pre,
    sc_regional_2500$rmspe_pre
  ),
  ATT_Post = c(
    sc_standard$att_post,
    sc_close_1500$att_post,
    sc_regional_2500$att_post
  ),
  Dist_Promedio_km = c(
    weighted.mean(sc_standard$weights$distance_to_tx_km, sc_standard$weights$weight),
    weighted.mean(sc_close_1500$weights$distance_to_tx_km, sc_close_1500$weights$weight),
    weighted.mean(sc_regional_2500$weights$distance_to_tx_km, sc_regional_2500$weights$weight)
  )
)

print(comparison_table)

# Guardar tabla
write.csv(comparison_table,
          "results/synthetic_control/comparison_table.csv",
          row.names = FALSE)

# ───────────────────────────────────────────────
# 6. VISUALIZACIONES
# ───────────────────────────────────────────────
cat("\n📊 Generando visualizaciones...\n")

# Función para crear gráfico de series de tiempo
plot_synth_comparison <- function(sc_list, title) {

  # Extraer datos
  df_plot <- data.frame(
    year = 1992:2007,
    texas = as.numeric(sc_list[[1]]$dataprep$Y1plot)
  )

  # Agregar cada variante sintética
  for (i in 1:length(sc_list)) {
    sc <- sc_list[[i]]
    synth_y <- sc$dataprep$Y0plot %*% sc$synth$solution.w
    df_plot[[sc$label]] <- as.numeric(synth_y)
  }

  # Transformar a formato largo
  df_long <- df_plot %>%
    pivot_longer(-year, names_to = "serie", values_to = "lfpr")

  # Crear gráfico
  p <- ggplot(df_long, aes(x = year, y = lfpr, color = serie, linetype = serie)) +
    geom_line(linewidth = 1.2) +
    geom_vline(xintercept = 1997.5, linetype = "dashed", color = "gray50") +
    geom_vline(xintercept = 2003.5, linetype = "dashed", color = "gray50") +
    scale_color_manual(
      values = c(
        "texas" = "#e41a1c",
        "SC Estándar (Baseline)" = "#377eb8",
        "SC Espacial (< 1500 km)" = "#4daf4a",
        "SC Espacial (< 2500 km)" = "#984ea3"
      )
    ) +
    scale_linetype_manual(
      values = c(
        "texas" = "solid",
        "SC Estándar (Baseline)" = "dashed",
        "SC Espacial (< 1500 km)" = "dotted",
        "SC Espacial (< 2500 km)" = "dotdash"
      )
    ) +
    labs(
      title = title,
      subtitle = "Comparación de Synthetic Control Estándar vs con Restricciones Espaciales",
      x = "Año",
      y = "Labor Force Participation Rate (%)",
      color = "Serie",
      linetype = "Serie",
      caption = "Líneas verticales: 1997 (HEL), 2003 (HELOC)"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(size = 14, face = "bold"),
      legend.position = "bottom",
      legend.direction = "vertical"
    )

  return(p)
}

# Gráfico comparativo principal
p_comparison <- plot_synth_comparison(
  sc_list = list(sc_standard, sc_close_1500, sc_regional_2500),
  title = "Texas vs Synthetic Control - Comparación Espacial"
)

ggsave(
  "results/synthetic_control/comparison_timeseries.png",
  p_comparison,
  width = 12, height = 8, dpi = 300, bg = "white"
)

cat("  ✓ Gráfico de series temporales guardado\n")

# ───────────────────────────────────────────────
# 7. MAPA DE PESOS - SC ESTÁNDAR
# ───────────────────────────────────────────────
cat("\n🗺️  Generando mapas de pesos...\n")

# Función para crear mapa de pesos
plot_weights_map <- function(sc_result, title) {

  # Preparar datos para mapa
  weights_only <- sc_result$weights %>%
    select(state_id, weight, distance_to_tx_km)

  weights_for_map <- us_states %>%
    left_join(weights_only, by = c("statefips" = "state_id")) %>%
    mutate(
      weight = ifelse(is.na(weight), 0, weight),
      weight_pct = weight * 100
    )

  # Crear mapa
  p <- ggplot(weights_for_map) +
    geom_sf(aes(fill = weight_pct), color = "white", size = 0.2) +

    # Resaltar Texas
    geom_sf(data = weights_for_map %>% filter(STUSPS == "TX"),
            fill = "#e41a1c", color = "black", size = 1) +

    scale_fill_gradient(
      low = "#f7f7f7",
      high = "#377eb8",
      na.value = "#f7f7f7",
      limits = c(0, max(weights_for_map$weight_pct, na.rm = TRUE)),
      name = "Peso (%)",
      breaks = seq(0, 100, 20)
    ) +

    labs(
      title = title,
      subtitle = sprintf("Texas (rojo) vs Estados Control | N donantes = %d",
                        nrow(sc_result$weights)),
      caption = "Fuente: Elaboración propia con método Synthetic Control (Abadie et al.)"
    ) +

    theme_void() +
    theme(
      plot.title = element_text(size = 14, face = "bold", hjust = 0.5),
      plot.subtitle = element_text(size = 11, hjust = 0.5),
      plot.caption = element_text(size = 9, hjust = 0),
      legend.position = "right"
    )

  return(p)
}

# Mapa SC Estándar
p_map_standard <- plot_weights_map(
  sc_standard,
  "Synthetic Control Estándar - Pesos de Estados"
)

ggsave(
  "results/synthetic_control/map_weights_standard.png",
  p_map_standard,
  width = 12, height = 8, dpi = 300, bg = "white"
)

# Mapa SC 1500km
p_map_1500 <- plot_weights_map(
  sc_close_1500,
  "Synthetic Control < 1500 km - Pesos de Estados"
)

ggsave(
  "results/synthetic_control/map_weights_1500km.png",
  p_map_1500,
  width = 12, height = 8, dpi = 300, bg = "white"
)

# Mapa SC 2500km
p_map_2500 <- plot_weights_map(
  sc_regional_2500,
  "Synthetic Control < 2500 km - Pesos de Estados"
)

ggsave(
  "results/synthetic_control/map_weights_2500km.png",
  p_map_2500,
  width = 12, height = 8, dpi = 300, bg = "white"
)

cat("  ✓ Mapas de pesos guardados (3 variantes)\n")

# ───────────────────────────────────────────────
# 8. MAPA DE DISTANCIAS A TEXAS
# ───────────────────────────────────────────────
cat("\n📏 Generando mapa de distancias a Texas...\n")

distances_for_map <- us_states %>%
  left_join(centroids %>% select(statefips, distance_to_tx_km),
            by = "statefips")

p_distances <- ggplot(distances_for_map) +
  geom_sf(aes(fill = distance_to_tx_km), color = "white", size = 0.2) +

  # Resaltar Texas
  geom_sf(data = distances_for_map %>% filter(STUSPS == "TX"),
          fill = "#e41a1c", color = "black", size = 1.2) +

  # Círculos de distancia (1500 km y 2500 km desde centroide de Texas)
  annotate("text", x = texas_centroid$lon, y = texas_centroid$lat + 3,
           label = "Texas", fontface = "bold", color = "black", size = 5) +

  scale_fill_viridis_c(
    option = "plasma",
    name = "Distancia\na Texas (km)",
    labels = scales::comma
  ) +

  labs(
    title = "Distancia Geográfica a Texas",
    subtitle = "Calculado desde centroides estatales | Distancia geodésica (Haversine)",
    caption = "Estados más cercanos: Louisiana, Oklahoma, Arkansas, New Mexico\nEstados más lejanos: Maine, Washington, Vermont"
  ) +

  theme_void() +
  theme(
    plot.title = element_text(size = 14, face = "bold", hjust = 0.5),
    plot.subtitle = element_text(size = 11, hjust = 0.5),
    plot.caption = element_text(size = 9, hjust = 0),
    legend.position = "right"
  )

ggsave(
  "results/synthetic_control/map_distances_to_texas.png",
  p_distances,
  width = 12, height = 8, dpi = 300, bg = "white"
)

cat("  ✓ Mapa de distancias guardado\n")

# ───────────────────────────────────────────────
# 9. GRÁFICO DE GAPS (EFECTOS PLACEBO)
# ───────────────────────────────────────────────
cat("\n📉 Generando gráfico de gaps...\n")

gaps_df <- data.frame(
  year = 1992:2007,
  gap_standard = as.numeric(sc_standard$gaps),
  gap_1500km = as.numeric(sc_close_1500$gaps),
  gap_2500km = as.numeric(sc_regional_2500$gaps)
) %>%
  pivot_longer(-year, names_to = "metodo", values_to = "gap")

p_gaps <- ggplot(gaps_df, aes(x = year, y = gap, color = metodo, linetype = metodo)) +
  geom_line(linewidth = 1.2) +
  geom_hline(yintercept = 0, linetype = "solid", color = "gray30") +
  geom_vline(xintercept = 1997.5, linetype = "dashed", color = "gray50") +
  geom_vline(xintercept = 2003.5, linetype = "dashed", color = "gray50") +

  scale_color_manual(
    values = c(
      "gap_standard" = "#377eb8",
      "gap_1500km" = "#4daf4a",
      "gap_2500km" = "#984ea3"
    ),
    labels = c(
      "gap_standard" = "SC Estándar",
      "gap_1500km" = "SC < 1500 km",
      "gap_2500km" = "SC < 2500 km"
    )
  ) +

  scale_linetype_manual(
    values = c(
      "gap_standard" = "solid",
      "gap_1500km" = "dashed",
      "gap_2500km" = "dotted"
    ),
    labels = c(
      "gap_standard" = "SC Estándar",
      "gap_1500km" = "SC < 1500 km",
      "gap_2500km" = "SC < 2500 km"
    )
  ) +

  labs(
    title = "Gaps: Texas - Synthetic Control",
    subtitle = "Efecto estimado del tratamiento (HEL/HELOC)",
    x = "Año",
    y = "Gap en LFPR (puntos porcentuales)",
    color = "Método",
    linetype = "Método",
    caption = "Gap negativo = Reducción en LFPR de Texas relativa al control sintético"
  ) +

  theme_minimal() +
  theme(
    plot.title = element_text(size = 14, face = "bold"),
    legend.position = "bottom"
  )

ggsave(
  "results/synthetic_control/gaps_comparison.png",
  p_gaps,
  width = 12, height = 8, dpi = 300, bg = "white"
)

cat("  ✓ Gráfico de gaps guardado\n")

# ───────────────────────────────────────────────
# 10. TABLA DE PESOS PRINCIPALES
# ───────────────────────────────────────────────
cat("\n📋 Generando tablas de pesos...\n")

# Top 10 pesos - SC Estándar
top_weights_standard <- sc_standard$weights %>%
  arrange(desc(weight)) %>%
  head(10) %>%
  mutate(
    weight_pct = weight * 100,
    cumulative = cumsum(weight_pct)
  ) %>%
  select(NAME, STUSPS, weight_pct, distance_to_tx_km, cumulative)

write.csv(top_weights_standard,
          "results/synthetic_control/top_weights_standard.csv",
          row.names = FALSE)

# Top 10 pesos - SC 1500km
top_weights_1500 <- sc_close_1500$weights %>%
  arrange(desc(weight)) %>%
  head(10) %>%
  mutate(
    weight_pct = weight * 100,
    cumulative = cumsum(weight_pct)
  ) %>%
  select(NAME, STUSPS, weight_pct, distance_to_tx_km, cumulative)

write.csv(top_weights_1500,
          "results/synthetic_control/top_weights_1500km.csv",
          row.names = FALSE)

cat("  ✓ Tablas de pesos guardadas\n")

# ───────────────────────────────────────────────
# RESUMEN FINAL
# ───────────────────────────────────────────────
cat("\n", rep("═", 70), "\n", sep = "")
cat("✅ SYNTHETIC CONTROL ESPACIAL - COMPLETADO\n")
cat(rep("═", 70), "\n\n", sep = "")

cat("📁 Archivos generados:\n")
cat("   • comparison_table.csv - Tabla comparativa de métodos\n")
cat("   • comparison_timeseries.png - Series temporales comparadas\n")
cat("   • map_weights_standard.png - Mapa de pesos SC estándar\n")
cat("   • map_weights_1500km.png - Mapa de pesos SC < 1500km\n")
cat("   • map_weights_2500km.png - Mapa de pesos SC < 2500km\n")
cat("   • map_distances_to_texas.png - Mapa de distancias\n")
cat("   • gaps_comparison.png - Gráfico de gaps\n")
cat("   • top_weights_standard.csv - Top 10 pesos SC estándar\n")
cat("   • top_weights_1500km.csv - Top 10 pesos SC < 1500km\n\n")

cat("📊 Resultados Principales:\n")
cat(sprintf("   • SC Estándar: ATT = %.3f pp, RMSPE = %.4f\n",
            sc_standard$att_post, sc_standard$rmspe_pre))
cat(sprintf("   • SC < 1500 km: ATT = %.3f pp, RMSPE = %.4f\n",
            sc_close_1500$att_post, sc_close_1500$rmspe_pre))
cat(sprintf("   • SC < 2500 km: ATT = %.3f pp, RMSPE = %.4f\n",
            sc_regional_2500$att_post, sc_regional_2500$rmspe_pre))

cat("\n💡 Interpretación:\n")
if (abs(sc_standard$att_post - sc_close_1500$att_post) < 0.2) {
  cat("   ✅ Los resultados son ROBUSTOS a la restricción espacial\n")
  cat("   → El efecto estimado no depende de estados lejanos\n")
  cat("   → Fortalece la validez del diseño\n")
} else {
  cat("   ⚠️  Los resultados varían con la restricción espacial\n")
  cat("   → El efecto puede depender de estados específicos\n")
  cat("   → Revisar sensibilidad de pesos\n")
}

cat("\n🎉 Análisis completado exitosamente!\n")
