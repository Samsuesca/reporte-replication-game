# ═══════════════════════════════════════════════════════════════════════════════
# PANEL COMPARATIVO DE MAPAS - Replicación Kumar & Liang (2024)
# ═══════════════════════════════════════════════════════════════════════════════
# Script para generar figuras de panel comparando Pre vs Post tratamiento
# ═══════════════════════════════════════════════════════════════════════════════

suppressPackageStartupMessages({
  library(sf)
  library(dplyr)
  library(ggplot2)
  library(patchwork)
  library(viridis)
  library(haven)
})

setwd("~/Documents/Maestria/ReplicationGames/trabajo")

cat("🎨 Generando paneles comparativos de mapas\n\n")

# ───────────────────────────────────────────────
# Cargar datos
# ───────────────────────────────────────────────
us_states <- st_read("data/cb_2018_us_state_5m/cb_2018_us_state_5m.shp", quiet = TRUE) %>%
  mutate(statefips = as.numeric(STATEFP)) %>%
  filter(!STUSPS %in% c("AK", "HI", "PR", "VI", "GU", "MP", "AS"))

panel <- read_dta("data/state_year_panel_dataset.dta") %>%
  filter(year >= 1992 & year <= 2007)

us_panel <- us_states %>%
  left_join(panel, by = "statefips")

# Tema
theme_map_panel <- function() {
  theme_void() +
    theme(
      plot.title = element_text(size = 12, face = "bold", hjust = 0.5),
      plot.subtitle = element_text(size = 9, hjust = 0.5, color = "gray40"),
      legend.position = "bottom",
      legend.title = element_text(size = 9, face = "bold"),
      legend.text = element_text(size = 8),
      legend.key.width = unit(1.2, "cm"),
      plot.margin = margin(5, 5, 5, 5)
    )
}

# ───────────────────────────────────────────────
# PANEL 1: LFPR - Evolución Pre/Post
# ───────────────────────────────────────────────
cat("📊 Panel 1: Evolución LFPR (3 periodos)\n")

# Pre-tratamiento
lfpr_pre <- us_panel %>%
  filter(year >= 1992 & year <= 1997) %>%
  group_by(statefips, STUSPS, geometry) %>%
  summarise(lfpr = mean(lfpr, na.rm = TRUE), .groups = "drop") %>%
  st_as_sf()

p_pre <- ggplot(lfpr_pre) +
  geom_sf(aes(fill = lfpr), color = "white", size = 0.1) +
  geom_sf(data = lfpr_pre %>% filter(STUSPS == "TX"),
          aes(fill = lfpr), color = "red", size = 0.8) +
  scale_fill_viridis_c(option = "inferno", limits = c(59, 72),
                       labels = function(x) paste0(round(x, 1), "%")) +
  labs(title = "Pre-HEL (1992-1997)", fill = "LFPR") +
  theme_map_panel()

# Post-HEL
lfpr_post1 <- us_panel %>%
  filter(year >= 1998 & year <= 2003) %>%
  group_by(statefips, STUSPS, geometry) %>%
  summarise(lfpr = mean(lfpr, na.rm = TRUE), .groups = "drop") %>%
  st_as_sf()

p_post1 <- ggplot(lfpr_post1) +
  geom_sf(aes(fill = lfpr), color = "white", size = 0.1) +
  geom_sf(data = lfpr_post1 %>% filter(STUSPS == "TX"),
          aes(fill = lfpr), color = "red", size = 0.8) +
  scale_fill_viridis_c(option = "inferno", limits = c(59, 72),
                       labels = function(x) paste0(round(x, 1), "%")) +
  labs(title = "Post-HEL (1998-2003)", fill = "LFPR") +
  theme_map_panel()

# Post-HELOC
lfpr_post2 <- us_panel %>%
  filter(year >= 2004 & year <= 2007) %>%
  group_by(statefips, STUSPS, geometry) %>%
  summarise(lfpr = mean(lfpr, na.rm = TRUE), .groups = "drop") %>%
  st_as_sf()

p_post2 <- ggplot(lfpr_post2) +
  geom_sf(aes(fill = lfpr), color = "white", size = 0.1) +
  geom_sf(data = lfpr_post2 %>% filter(STUSPS == "TX"),
          aes(fill = lfpr), color = "red", size = 0.8) +
  scale_fill_viridis_c(option = "inferno", limits = c(59, 72),
                       labels = function(x) paste0(round(x, 1), "%")) +
  labs(title = "Post-HELOC (2004-2007)", fill = "LFPR") +
  theme_map_panel()

# Combinar
panel_lfpr <- p_pre + p_post1 + p_post2 +
  plot_layout(guides = "collect", ncol = 3) +
  plot_annotation(
    title = "Labor Force Participation Rate: Evolución por Periodo",
    subtitle = "Texas resaltado en rojo | Reformas: 1997 (HEL) y 2003 (HELOC)",
    caption = "Fuente: BLS-LAUS | Replicación Kumar & Liang (2024)",
    theme = theme(
      plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
      plot.subtitle = element_text(size = 11, hjust = 0.5),
      plot.caption = element_text(size = 9, hjust = 0)
    )
  ) &
  theme(legend.position = "bottom")

ggsave("results/maps/static/panel_lfpr_3periodos.png",
       panel_lfpr, width = 15, height = 6, dpi = 300, bg = "white")

cat("  ✓ Guardado: panel_lfpr_3periodos.png\n\n")

# ───────────────────────────────────────────────
# PANEL 2: LFPR vs House Prices (Pre-tratamiento)
# ───────────────────────────────────────────────
cat("📊 Panel 2: LFPR vs House Prices (Pre-tratamiento)\n")

data_pre <- us_panel %>%
  filter(year >= 1992 & year <= 1997) %>%
  group_by(statefips, STUSPS, geometry) %>%
  summarise(
    lfpr = mean(lfpr, na.rm = TRUE),
    hpi = mean(exp(lnhpifhfa), na.rm = TRUE),
    .groups = "drop"
  ) %>%
  st_as_sf()

p_lfpr_pre2 <- ggplot(data_pre) +
  geom_sf(aes(fill = lfpr), color = "white", size = 0.1) +
  geom_sf(data = data_pre %>% filter(STUSPS == "TX"),
          aes(fill = lfpr), color = "red", size = 0.8) +
  scale_fill_viridis_c(option = "inferno",
                       labels = function(x) paste0(round(x, 1), "%")) +
  labs(title = "LFPR", fill = "LFPR (%)") +
  theme_map_panel()

p_hpi_pre <- ggplot(data_pre) +
  geom_sf(aes(fill = hpi), color = "white", size = 0.1) +
  geom_sf(data = data_pre %>% filter(STUSPS == "TX"),
          aes(fill = hpi), color = "red", size = 0.8) +
  scale_fill_viridis_c(option = "turbo", direction = 1) +
  labs(title = "House Price Index", fill = "HPI") +
  theme_map_panel()

panel_pre <- p_lfpr_pre2 + p_hpi_pre +
  plot_annotation(
    title = "LFPR vs House Prices: Pre-Tratamiento (1992-1997)",
    subtitle = "Estableciendo baseline antes de las reformas en Texas",
    caption = "Fuente: BLS-LAUS, FHFA | Replicación Kumar & Liang (2024)",
    theme = theme(
      plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
      plot.subtitle = element_text(size = 11, hjust = 0.5)
    )
  )

ggsave("results/maps/static/panel_lfpr_hpi_pre.png",
       panel_pre, width = 14, height = 6, dpi = 300, bg = "white")

cat("  ✓ Guardado: panel_lfpr_hpi_pre.png\n\n")

# ───────────────────────────────────────────────
# PANEL 3: Cambios Pre vs Post
# ───────────────────────────────────────────────
cat("📊 Panel 3: Cambios LFPR y HPI (Pre vs Post)\n")

# Calcular cambios
changes <- us_panel %>%
  mutate(period = if_else(year < 1998, "pre", "post")) %>%
  st_drop_geometry() %>%
  group_by(statefips, STUSPS, period) %>%
  summarise(
    lfpr = mean(lfpr, na.rm = TRUE),
    hpi = mean(exp(lnhpifhfa), na.rm = TRUE),
    .groups = "drop"
  ) %>%
  tidyr::pivot_wider(
    names_from = period,
    values_from = c(lfpr, hpi),
    id_cols = c(statefips, STUSPS)
  ) %>%
  mutate(
    lfpr_change = lfpr_post - lfpr_pre,
    hpi_change = hpi_post - hpi_pre
  ) %>%
  left_join(us_states %>% select(statefips, geometry), by = "statefips") %>%
  st_as_sf()

p_lfpr_change <- ggplot(changes) +
  geom_sf(aes(fill = lfpr_change), color = "white", size = 0.1) +
  geom_sf(data = changes %>% filter(STUSPS == "TX"),
          aes(fill = lfpr_change), color = "red", size = 0.8) +
  scale_fill_gradient2(
    low = "#b2182b", mid = "white", high = "#2166ac",
    midpoint = 0,
    labels = function(x) paste0(ifelse(x > 0, "+", ""), round(x, 1), " pp")
  ) +
  labs(title = "Cambio en LFPR", fill = "Δ LFPR") +
  theme_map_panel()

p_hpi_change <- ggplot(changes) +
  geom_sf(aes(fill = hpi_change), color = "white", size = 0.1) +
  geom_sf(data = changes %>% filter(STUSPS == "TX"),
          aes(fill = hpi_change), color = "red", size = 0.8) +
  scale_fill_gradient2(
    low = "#2166ac", mid = "#f7f7f7", high = "#b2182b",
    midpoint = 0,
    labels = function(x) paste0(ifelse(x > 0, "+", ""), round(x, 1))
  ) +
  labs(title = "Cambio en House Price Index", fill = "Δ HPI") +
  theme_map_panel()

panel_changes <- p_lfpr_change + p_hpi_change +
  plot_annotation(
    title = "Cambios: Pre (1992-1997) vs Post (1998-2007)",
    subtitle = "LFPR cae en Texas mientras precios suben en todo el país",
    caption = "Fuente: BLS-LAUS, FHFA | Replicación Kumar & Liang (2024)",
    theme = theme(
      plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
      plot.subtitle = element_text(size = 11, hjust = 0.5)
    )
  )

ggsave("results/maps/static/panel_cambios_lfpr_hpi.png",
       panel_changes, width = 14, height = 6, dpi = 300, bg = "white")

cat("  ✓ Guardado: panel_cambios_lfpr_hpi.png\n\n")

# ───────────────────────────────────────────────
# PANEL 4: Variables de Control (Pre-tratamiento)
# ───────────────────────────────────────────────
cat("📊 Panel 4: Variables de Control\n")

controls_pre <- us_panel %>%
  filter(year >= 1992 & year <= 1997) %>%
  group_by(statefips, STUSPS, geometry) %>%
  summarise(
    homeownership = mean(ownhome, na.rm = TRUE),
    tax_rate = mean(sttaxr * 100, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  st_as_sf()

p_home <- ggplot(controls_pre) +
  geom_sf(aes(fill = homeownership), color = "white", size = 0.1) +
  geom_sf(data = controls_pre %>% filter(STUSPS == "TX"),
          aes(fill = homeownership), color = "red", size = 0.8) +
  scale_fill_viridis_c(option = "mako", direction = -1,
                       labels = function(x) paste0(round(x, 1), "%")) +
  labs(title = "Homeownership Rate", fill = "%") +
  theme_map_panel()

p_tax <- ggplot(controls_pre) +
  geom_sf(aes(fill = tax_rate), color = "white", size = 0.1) +
  geom_sf(data = controls_pre %>% filter(STUSPS == "TX"),
          aes(fill = tax_rate), color = "red", size = 0.8) +
  scale_fill_viridis_c(option = "viridis", direction = 1,
                       labels = function(x) paste0(round(x, 2), "%")) +
  labs(title = "State Tax Rate", fill = "%") +
  theme_map_panel()

panel_controls <- p_home + p_tax +
  plot_annotation(
    title = "Variables de Control: Pre-Tratamiento (1992-1997)",
    subtitle = "Homeownership determina exposición al tratamiento",
    caption = "Fuente: Census, NBER | Replicación Kumar & Liang (2024)",
    theme = theme(
      plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
      plot.subtitle = element_text(size = 11, hjust = 0.5)
    )
  )

ggsave("results/maps/static/panel_controles.png",
       panel_controls, width = 14, height = 6, dpi = 300, bg = "white")

cat("  ✓ Guardado: panel_controles.png\n\n")

# ───────────────────────────────────────────────
# Resumen
# ───────────────────────────────────────────────
cat(rep("═", 60), "\n", sep = "")
cat("✅ Paneles comparativos generados\n")
cat(rep("═", 60), "\n\n", sep = "")

cat("📁 Archivos generados en results/maps/static/:\n")
cat("   • panel_lfpr_3periodos.png\n")
cat("   • panel_lfpr_hpi_pre.png\n")
cat("   • panel_cambios_lfpr_hpi.png\n")
cat("   • panel_controles.png\n\n")

cat("🎉 Proceso completado!\n")
