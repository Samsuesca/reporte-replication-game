# ═══════════════════════════════════════════════════════════════════════════════
# MAPAS PARA REPLICACIÓN KUMAR & LIANG (2024)
# Labor Market Effects of Credit Constraints
# ═══════════════════════════════════════════════════════════════════════════════
# Autor: Angel Samuel Suesca Rios
# Fecha: Octubre 2025
# ═══════════════════════════════════════════════════════════════════════════════

# ───────────────────────────────────────────────
# 0. Paquetes necesarios
# ───────────────────────────────────────────────
suppressPackageStartupMessages({
  library(sf)
  library(dplyr)
  library(ggplot2)
  library(gganimate)
  library(viridis)
  library(haven)
  library(tidyr)
  library(gifski)
  library(scales)
})

cat("📦 Paquetes cargados exitosamente\n")
gc()

# ───────────────────────────────────────────────
# 1. Configurar directorios
# ───────────────────────────────────────────────
setwd("~/Documents/Maestria/ReplicationGames/trabajo")

# Crear carpetas de output
dir.create("results/maps", showWarnings = FALSE, recursive = TRUE)
dir.create("results/maps/static", showWarnings = FALSE)
dir.create("results/maps/animated", showWarnings = FALSE)

cat("✓ Directorios configurados\n")

# ───────────────────────────────────────────────
# 2. Leer shapefile de estados
# ───────────────────────────────────────────────
cat("\n📍 Cargando shapefile de estados...\n")

us_states <- st_read("data/cb_2018_us_state_5m/cb_2018_us_state_5m.shp",
                     quiet = TRUE) %>%
  mutate(
    statefips = as.numeric(STATEFP),
    state_name = NAME,
    state_abbr = STUSPS
  ) %>%
  # Excluir Alaska, Hawaii, Puerto Rico, territorios
  filter(!state_abbr %in% c("AK", "HI", "PR", "VI", "GU", "MP", "AS"))

cat("✓ Shapefile cargado:", nrow(us_states), "estados\n")

# ───────────────────────────────────────────────
# 3. Leer panel de datos
# ───────────────────────────────────────────────
cat("\n📊 Cargando panel de datos...\n")

panel <- read_dta("data/state_year_panel_dataset.dta") %>%
  filter(year >= 1992 & year <= 2007) %>%  # Periodo del paper
  mutate(
    # Variables clave
    lfpr_level = lfpr,
    house_price_index = exp(lnhpifhfa),
    real_wage_manuf = exp(lnrahem),
    tax_rate_pct = sttaxr * 100,
    homeownership_rate = ownhome,

    # Variables per capita
    pop_millions = beapop / 1000000,

    # Identificar periodos
    period = case_when(
      year < 1998 ~ "Pre-HEL (1992-1997)",
      year >= 1998 & year < 2004 ~ "Post-HEL (1998-2003)",
      year >= 2004 ~ "Post-HELOC (2004-2007)"
    ),

    # Identificar Texas
    state_type = if_else(texas == 1, "Texas (Tratado)", "Control")
  )

cat("✓ Panel cargado:", nrow(panel), "observaciones\n")
cat("  Estados:", length(unique(panel$statefips)), "\n")
cat("  Años:", min(panel$year), "-", max(panel$year), "\n")

# ───────────────────────────────────────────────
# 4. Merge shapefile + panel
# ───────────────────────────────────────────────
cat("\n🔗 Uniendo shapefile con datos...\n")

us_panel <- us_states %>%
  left_join(panel, by = "statefips")

cat("✓ Merge completado:", nrow(us_panel), "filas\n")

# ───────────────────────────────────────────────
# 5. Tema personalizado para mapas
# ───────────────────────────────────────────────
theme_map <- function() {
  theme_minimal() +
    theme(
      axis.text = element_blank(),
      axis.title = element_blank(),
      axis.ticks = element_blank(),
      panel.grid = element_blank(),
      plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
      plot.subtitle = element_text(size = 12, hjust = 0.5, color = "gray40"),
      plot.caption = element_text(size = 9, hjust = 0, color = "gray50"),
      legend.position = "bottom",
      legend.title = element_text(size = 10, face = "bold"),
      legend.text = element_text(size = 9),
      legend.key.width = unit(1.5, "cm")
    )
}

# ───────────────────────────────────────────────
# 6. Función para mapas estáticos (promedio periodo)
# ───────────────────────────────────────────────
map_static <- function(data, var, period_filter, file_name,
                       title, subtitle = NULL, caption = NULL,
                       color_scale = "viridis", direction = 1,
                       format_fn = scales::comma) {

  cat("  Generando mapa estático:", title, "\n")

  # Filtrar y promediar
  map_data <- data %>%
    filter(period == period_filter) %>%
    group_by(statefips, state_name, state_abbr, state_type, geometry) %>%
    summarise(
      value = mean(.data[[var]], na.rm = TRUE),
      .groups = "drop"
    ) %>%
    st_as_sf()

  # Crear mapa
  p <- ggplot(map_data) +
    geom_sf(aes(fill = value), color = "white", size = 0.2) +

    # Resaltar Texas
    geom_sf(data = map_data %>% filter(state_abbr == "TX"),
            aes(fill = value), color = "red", size = 1) +

    scale_fill_viridis_c(
      option = color_scale,
      direction = direction,
      na.value = "grey90",
      labels = format_fn,
      name = NULL
    ) +

    labs(
      title = title,
      subtitle = subtitle,
      caption = caption
    ) +

    theme_map()

  # Guardar
  ggsave(
    filename = paste0("results/maps/static/", file_name, ".png"),
    plot = p,
    width = 12, height = 8, dpi = 300, bg = "white"
  )

  return(p)
}

# ───────────────────────────────────────────────
# 7. Función para mapas animados (GIF)
# ───────────────────────────────────────────────
map_animated <- function(data, var, file_name,
                         title_base, subtitle = NULL,
                         color_scale = "viridis", direction = 1,
                         format_fn = scales::comma) {

  cat("  Generando GIF:", title_base, "\n")

  # Preparar datos
  map_data <- data %>%
    filter(!is.na(.data[[var]])) %>%
    select(statefips, state_name, state_abbr, year, period,
           state_type, value = all_of(var)) %>%
    st_as_sf()

  # Crear animación
  anim <- ggplot(map_data) +
    geom_sf(aes(fill = value), color = "white", size = 0.2) +

    # Resaltar Texas
    geom_sf(data = map_data %>% filter(state_abbr == "TX"),
            aes(fill = value), color = "red", size = 1) +

    scale_fill_viridis_c(
      option = color_scale,
      direction = direction,
      na.value = "grey90",
      labels = format_fn,
      name = NULL
    ) +

    # Líneas verticales para tratamiento
    geom_vline(xintercept = 1997.5, linetype = "dashed",
               color = "red", alpha = 0) +  # Solo para referencia

    labs(
      title = paste0(title_base, " - {closest_state}"),
      subtitle = subtitle,
      caption = "Replicación Kumar & Liang (2024) | Línea roja = Texas (tratado)"
    ) +

    theme_map() +

    # Animación
    transition_states(year, transition_length = 2, state_length = 1) +
    ease_aes('cubic-in-out')

  # Renderizar y guardar
  anim_save(
    filename = paste0("results/maps/animated/", file_name, ".gif"),
    animation = anim,
    width = 1000, height = 700, res = 150,
    fps = 10, duration = 16,  # 16 años
    renderer = gifski_renderer()
  )

  cat("    ✓ GIF guardado\n")
}

# ───────────────────────────────────────────────
# 8. GENERAR MAPAS PRINCIPALES
# ───────────────────────────────────────────────
cat("\n" , rep("═", 60), "\n", sep = "")
cat("GENERANDO MAPAS\n")
cat(rep("═", 60), "\n\n", sep = "")

# ═══════════════════════════════════════════════
# 8.1 Labor Force Participation Rate (LFPR)
# ═══════════════════════════════════════════════
cat("🗺️  1. LFPR (Variable dependiente principal)\n")

# Mapa estático Pre-tratamiento
map_static(
  data = us_panel,
  var = "lfpr_level",
  period_filter = "Pre-HEL (1992-1997)",
  file_name = "lfpr_pre_treatment",
  title = "Tasa de Participación Laboral (LFPR) - Pre-Tratamiento",
  subtitle = "Promedio 1992-1997 | Antes de reforma en Texas",
  caption = "Fuente: BLS-LAUS. Texas resaltado en rojo.",
  color_scale = "inferno",
  format_fn = function(x) paste0(round(x, 1), "%")
)

# Mapa estático Post-HEL
map_static(
  data = us_panel,
  var = "lfpr_level",
  period_filter = "Post-HEL (1998-2003)",
  file_name = "lfpr_post_hel",
  title = "Tasa de Participación Laboral (LFPR) - Post-HEL",
  subtitle = "Promedio 1998-2003 | Después de legalización Home Equity Loans",
  caption = "Fuente: BLS-LAUS. Texas resaltado en rojo.",
  color_scale = "inferno",
  format_fn = function(x) paste0(round(x, 1), "%")
)

# Mapa estático Post-HELOC
map_static(
  data = us_panel,
  var = "lfpr_level",
  period_filter = "Post-HELOC (2004-2007)",
  file_name = "lfpr_post_heloc",
  title = "Tasa de Participación Laboral (LFPR) - Post-HELOC",
  subtitle = "Promedio 2004-2007 | Después de legalización HELOC",
  caption = "Fuente: BLS-LAUS. Texas resaltado en rojo.",
  color_scale = "inferno",
  format_fn = function(x) paste0(round(x, 1), "%")
)

# GIF animado
map_animated(
  data = us_panel,
  var = "lfpr_level",
  file_name = "lfpr_evolution",
  title_base = "Evolución LFPR",
  subtitle = "1992-2007 | Reformas: 1997 (HEL) y 2003 (HELOC)",
  color_scale = "inferno",
  format_fn = function(x) paste0(round(x, 1), "%")
)

# ═══════════════════════════════════════════════
# 8.2 House Price Index (Mecanismo principal)
# ═══════════════════════════════════════════════
cat("\n🗺️  2. House Price Index (Mecanismo)\n")

map_static(
  data = us_panel,
  var = "house_price_index",
  period_filter = "Pre-HEL (1992-1997)",
  file_name = "hpi_pre_treatment",
  title = "Índice de Precios de Vivienda - Pre-Tratamiento",
  subtitle = "Promedio 1992-1997",
  caption = "Fuente: FHFA. Base 100 = promedio nacional.",
  color_scale = "turbo",
  direction = 1,
  format_fn = function(x) round(x, 1)
)

map_static(
  data = us_panel,
  var = "house_price_index",
  period_filter = "Post-HELOC (2004-2007)",
  file_name = "hpi_post_heloc",
  title = "Índice de Precios de Vivienda - Post-HELOC",
  subtitle = "Promedio 2004-2007",
  caption = "Fuente: FHFA. Reforma permitió extraer equity de viviendas.",
  color_scale = "turbo",
  direction = 1,
  format_fn = function(x) round(x, 1)
)

map_animated(
  data = us_panel,
  var = "house_price_index",
  file_name = "hpi_evolution",
  title_base = "Evolución Precios de Vivienda",
  subtitle = "Índice FHFA | 1992-2007",
  color_scale = "turbo",
  direction = 1,
  format_fn = function(x) round(x, 1)
)

# ═══════════════════════════════════════════════
# 8.3 Homeownership Rate
# ═══════════════════════════════════════════════
cat("\n🗺️  3. Homeownership Rate\n")

map_static(
  data = us_panel,
  var = "homeownership_rate",
  period_filter = "Pre-HEL (1992-1997)",
  file_name = "homeownership_pre",
  title = "Tasa de Propietarios de Vivienda - Pre-Tratamiento",
  subtitle = "Promedio 1992-1997 | Solo propietarios se benefician de HEL",
  caption = "Fuente: Census Bureau via CPS.",
  color_scale = "mako",
  direction = -1,
  format_fn = function(x) paste0(round(x, 1), "%")
)

map_animated(
  data = us_panel,
  var = "homeownership_rate",
  file_name = "homeownership_evolution",
  title_base = "Evolución Tasa de Propietarios",
  subtitle = "1992-2007",
  color_scale = "mako",
  direction = -1,
  format_fn = function(x) paste0(round(x, 1), "%")
)

# ═══════════════════════════════════════════════
# 8.4 State Tax Rate
# ═══════════════════════════════════════════════
cat("\n🗺️  4. State Tax Rate (Variable de control)\n")

map_static(
  data = us_panel,
  var = "tax_rate_pct",
  period_filter = "Pre-HEL (1992-1997)",
  file_name = "taxrate_pre",
  title = "Tasa Impositiva Estatal - Pre-Tratamiento",
  subtitle = "Promedio 1992-1997 | Texas tiene impuestos bajos",
  caption = "Fuente: NBER Tax Database.",
  color_scale = "viridis",
  direction = 1,
  format_fn = function(x) paste0(round(x, 2), "%")
)

# ═══════════════════════════════════════════════
# 8.5 Population (para contexto)
# ═══════════════════════════════════════════════
cat("\n🗺️  5. Población (Contexto)\n")

map_static(
  data = us_panel,
  var = "pop_millions",
  period_filter = "Pre-HEL (1992-1997)",
  file_name = "population_1995",
  title = "Población Estatal - 1995",
  subtitle = "En millones de habitantes",
  caption = "Fuente: BEA. Pesos usados en regresiones.",
  color_scale = "rocket",
  direction = -1,
  format_fn = function(x) paste0(round(x, 1), "M")
)

# ───────────────────────────────────────────────
# 9. MAPA COMPARATIVO: Cambio en LFPR
# ───────────────────────────────────────────────
cat("\n🗺️  6. CAMBIO en LFPR (Pre vs Post)\n")

# Calcular diferencias
lfpr_change <- us_panel %>%
  filter(!is.na(lfpr_level)) %>%
  mutate(
    period_binary = if_else(year < 1998, "pre", "post")
  ) %>%
  st_drop_geometry() %>%
  group_by(statefips, state_name, state_abbr, state_type, period_binary) %>%
  summarise(lfpr_avg = mean(lfpr_level, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(
    names_from = period_binary,
    values_from = lfpr_avg,
    id_cols = c(statefips, state_name, state_abbr, state_type)
  ) %>%
  mutate(
    lfpr_change = post - pre
  ) %>%
  left_join(us_states %>% select(statefips, geometry), by = "statefips") %>%
  st_as_sf()

# Mapa de cambios
p_change <- ggplot(lfpr_change) +
  geom_sf(aes(fill = lfpr_change), color = "white", size = 0.2) +

  # Resaltar Texas
  geom_sf(data = lfpr_change %>% filter(state_abbr == "TX"),
          aes(fill = lfpr_change), color = "red", size = 1.5) +

  scale_fill_gradient2(
    low = "#b2182b",
    mid = "white",
    high = "#2166ac",
    midpoint = 0,
    na.value = "grey90",
    labels = function(x) paste0(ifelse(x > 0, "+", ""), round(x, 1), " pp"),
    name = "Cambio en LFPR"
  ) +

  labs(
    title = "Cambio en LFPR: Pre (1992-1997) vs Post (1998-2007)",
    subtitle = "Puntos porcentuales | Rojo = Reducción, Azul = Aumento",
    caption = "Fuente: BLS-LAUS. Texas (línea roja) muestra reducción relativa."
  ) +

  theme_map()

ggsave(
  filename = "results/maps/static/lfpr_change_pre_post.png",
  plot = p_change,
  width = 12, height = 8, dpi = 300, bg = "white"
)

# ───────────────────────────────────────────────
# 10. RESUMEN Y SALIDA
# ───────────────────────────────────────────────
cat("\n", rep("═", 60), "\n", sep = "")
cat("✅ MAPAS GENERADOS EXITOSAMENTE\n")
cat(rep("═", 60), "\n\n", sep = "")

cat("📁 Ubicación de archivos:\n")
cat("   • Mapas estáticos:  results/maps/static/\n")
cat("   • Mapas animados:   results/maps/animated/\n\n")

cat("📊 Archivos generados:\n")
static_files <- list.files("results/maps/static", pattern = "\\.png$")
animated_files <- list.files("results/maps/animated", pattern = "\\.gif$")

cat(sprintf("   • %d mapas estáticos (PNG)\n", length(static_files)))
cat(sprintf("   • %d mapas animados (GIF)\n", length(animated_files)))

cat("\n🎉 Proceso completado!\n")
