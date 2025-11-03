
# Carga las librerías

setwd("~/Documents/Maestria/ReplicationGames/trabajo")
library(sf)
library(dplyr)
library(geosphere)
# 1️⃣ Leer el shapefile
# Cambia el path si estás en otra carpeta
states <- st_read("data/cb_2018_us_state_5m/cb_2018_us_state_5m.shp")

# 2️⃣ Calcular centroides
states <- st_transform(states, crs = 4326)

states <- states %>%
  mutate(centroid = st_centroid(geometry)) %>%
  mutate(lon = st_coordinates(centroid)[,1],
         lat = st_coordinates(centroid)[,2])

# 3️⃣ Extraer coordenadas de Texas
texas_coords <- states %>%
  filter(STUSPS == "TX") %>%
  select(lon, lat) %>%
  as.data.frame()

# 4️⃣ Calcular distancia a Texas en km
states <- states %>%
  rowwise() %>%
  mutate(distance_to_texas_km = distGeo(c(lon, lat),
                                        c(texas_coords$lon, texas_coords$lat)) / 1000)

# 5️⃣ Agregar códigos CPS
state_cps <- tibble::tribble(
  ~NAME, ~statecps,
  "Alabama", 1, "Alaska", 2, "Arizona", 4, "Arkansas", 5, "California", 6,
  "Colorado", 8, "Connecticut", 9, "Delaware", 10, "District of Columbia", 11,
  "Florida", 12, "Georgia", 13, "Hawaii", 15, "Idaho", 16, "Illinois", 17,
  "Indiana", 18, "Iowa", 19, "Kansas", 20, "Kentucky", 21, "Louisiana", 22,
  "Maine", 23, "Maryland", 24, "Massachusetts", 25, "Michigan", 26, "Minnesota", 27,
  "Mississippi", 28, "Missouri", 29, "Montana", 30, "Nebraska", 31, "Nevada", 32,
  "New Hampshire", 33, "New Jersey", 34, "New Mexico", 35, "New York", 36,
  "North Carolina", 37, "North Dakota", 38, "Ohio", 39, "Oklahoma", 40,
  "Oregon", 41, "Pennsylvania", 42, "Rhode Island", 44, "South Carolina", 45,
  "South Dakota", 46, "Tennessee", 47, "Texas", 48, "Utah", 49, "Vermont", 50,
  "Virginia", 51, "Washington", 53, "West Virginia", 54, "Wisconsin", 55, "Wyoming", 56
)

# 6️⃣ Unir CPS con shapefile
states <- left_join(states, state_cps, by = "NAME")

# 7️⃣ Exportar CSV final
output <- states %>%
  st_drop_geometry() %>%
  select(NAME, STUSPS, statecps, distance_to_texas_km)

write.csv(output, "distance_to_texas.csv", row.names = FALSE)

cat("✅ Archivo generado: distance_to_texas.csv\n")
# Instala los paquetes si no los tienes
install.packages(c("sf", "dplyr", "geosphere"))

# Carga las librerías
library(sf)
library(dplyr)
library(geosphere)
setwd("~/Documents/Maestria/ReplicationGames/trabajo")
# 1️⃣ Leer el shapefile
# Cambia el path si estás en otra carpeta
states <- st_read("data/cb_2018_us_state_5m/cb_2018_us_state_5m.shp")
states <- st_transform(states, crs = 4326)
# 2️⃣ Calcular centroides
states <- states %>%
  mutate(centroid = st_centroid(geometry)) %>%
  mutate(lon = st_coordinates(centroid)[,1],
         lat = st_coordinates(centroid)[,2])

# 3️⃣ Extraer coordenadas de Texas
texas_coords <- states %>%
  filter(STUSPS == "TX") %>%
  select(lon, lat) %>%
  as.data.frame()

# 4️⃣ Calcular distancia a Texas en km
states <- states %>%
  rowwise() %>%
  mutate(distance_to_texas_km = distGeo(c(lon, lat),
                                        c(texas_coords$lon, texas_coords$lat)) / 1000)

# 5️⃣ Agregar códigos CPS
state_cps <- tibble::tribble(
  ~NAME, ~statecps,
  "Alabama", 1, "Alaska", 2, "Arizona", 4, "Arkansas", 5, "California", 6,
  "Colorado", 8, "Connecticut", 9, "Delaware", 10, "District of Columbia", 11,
  "Florida", 12, "Georgia", 13, "Hawaii", 15, "Idaho", 16, "Illinois", 17,
  "Indiana", 18, "Iowa", 19, "Kansas", 20, "Kentucky", 21, "Louisiana", 22,
  "Maine", 23, "Maryland", 24, "Massachusetts", 25, "Michigan", 26, "Minnesota", 27,
  "Mississippi", 28, "Missouri", 29, "Montana", 30, "Nebraska", 31, "Nevada", 32,
  "New Hampshire", 33, "New Jersey", 34, "New Mexico", 35, "New York", 36,
  "North Carolina", 37, "North Dakota", 38, "Ohio", 39, "Oklahoma", 40,
  "Oregon", 41, "Pennsylvania", 42, "Rhode Island", 44, "South Carolina", 45,
  "South Dakota", 46, "Tennessee", 47, "Texas", 48, "Utah", 49, "Vermont", 50,
  "Virginia", 51, "Washington", 53, "West Virginia", 54, "Wisconsin", 55, "Wyoming", 56
)

# 6️⃣ Unir CPS con shapefile
states <- left_join(states, state_cps, by = "NAME")

# 7️⃣ Exportar CSV final
output <- states %>%
  st_drop_geometry() %>%
  select(NAME, STUSPS, statecps, distance_to_texas_km)

write.csv(output, "distance_to_texas.csv", row.names = FALSE)

cat("✅ Archivo generado: distance_to_texas.csv\n")
# Instala los paquetes si no los tienes
install.packages(c("sf", "dplyr", "geosphere"))

# Carga las librerías
library(sf)
library(dplyr)
library(geosphere)
setwd("~/Documents/Maestria/ReplicationGames/trabajo")
# 1️⃣ Leer el shapefile
# Cambia el path si estás en otra carpeta
states <- st_read("data/cb_2018_us_state_5m/cb_2018_us_state_5m.shp")

# 2️⃣ Calcular centroides
states <- states %>%
  mutate(centroid = st_centroid(geometry)) %>%
  mutate(lon = st_coordinates(centroid)[,1],
         lat = st_coordinates(centroid)[,2])

# 3️⃣ Extraer coordenadas de Texas
texas_coords <- states %>%
  filter(STUSPS == "TX") %>%
  select(lon, lat) %>%
  as.data.frame()

# 4️⃣ Calcular distancia a Texas en km
states <- states %>%
  rowwise() %>%
  mutate(distance_to_texas_km = distGeo(c(lon, lat),
                                        c(texas_coords$lon, texas_coords$lat)) / 1000)

# 5️⃣ Agregar códigos CPS
state_cps <- tibble::tribble(
  ~NAME, ~statecps,
  "Alabama", 1, "Alaska", 2, "Arizona", 4, "Arkansas", 5, "California", 6,
  "Colorado", 8, "Connecticut", 9, "Delaware", 10, "District of Columbia", 11,
  "Florida", 12, "Georgia", 13, "Hawaii", 15, "Idaho", 16, "Illinois", 17,
  "Indiana", 18, "Iowa", 19, "Kansas", 20, "Kentucky", 21, "Louisiana", 22,
  "Maine", 23, "Maryland", 24, "Massachusetts", 25, "Michigan", 26, "Minnesota", 27,
  "Mississippi", 28, "Missouri", 29, "Montana", 30, "Nebraska", 31, "Nevada", 32,
  "New Hampshire", 33, "New Jersey", 34, "New Mexico", 35, "New York", 36,
  "North Carolina", 37, "North Dakota", 38, "Ohio", 39, "Oklahoma", 40,
  "Oregon", 41, "Pennsylvania", 42, "Rhode Island", 44, "South Carolina", 45,
  "South Dakota", 46, "Tennessee", 47, "Texas", 48, "Utah", 49, "Vermont", 50,
  "Virginia", 51, "Washington", 53, "West Virginia", 54, "Wisconsin", 55, "Wyoming", 56
)

# 6️⃣ Unir CPS con shapefile
states <- left_join(states, state_cps, by = "NAME")

# 7️⃣ Exportar CSV final
output <- states %>%
  st_drop_geometry() %>%
  select(NAME, STUSPS, statecps, distance_to_texas_km)

write.csv(output, "distance_to_texas.csv", row.names = FALSE)

cat("✅ Archivo generado: distance_to_texas.csv\n")
# Instala los paquetes si no los tienes
install.packages(c("sf", "dplyr", "geosphere"))

# Carga las librerías
library(sf)
library(dplyr)
library(geosphere)
setwd("~/Documents/Maestria/ReplicationGames/trabajo")
# 1️⃣ Leer el shapefile
# Cambia el path si estás en otra carpeta
states <- st_read("data/cb_2018_us_state_5m/cb_2018_us_state_5m.shp")
states <- st_transform(states, crs = 4326)
# 2️⃣ Calcular centroides
states <- states %>%
  mutate(centroid = st_centroid(geometry)) %>%
  mutate(lon = st_coordinates(centroid)[,1],
         lat = st_coordinates(centroid)[,2])

# 3️⃣ Extraer coordenadas de Texas
texas_coords <- states %>%
  filter(STUSPS == "TX") %>%
  select(lon, lat) %>%
  as.data.frame()

# 4️⃣ Calcular distancia a Texas en km
states <- states %>%
  rowwise() %>%
  mutate(distance_to_texas_km = distGeo(c(lon, lat),
                                        c(texas_coords$lon, texas_coords$lat)) / 1000)

# 5️⃣ Agregar códigos CPS
state_cps <- tibble::tribble(
  ~NAME, ~statecps,
  "Alabama", 1, "Alaska", 2, "Arizona", 4, "Arkansas", 5, "California", 6,
  "Colorado", 8, "Connecticut", 9, "Delaware", 10, "District of Columbia", 11,
  "Florida", 12, "Georgia", 13, "Hawaii", 15, "Idaho", 16, "Illinois", 17,
  "Indiana", 18, "Iowa", 19, "Kansas", 20, "Kentucky", 21, "Louisiana", 22,
  "Maine", 23, "Maryland", 24, "Massachusetts", 25, "Michigan", 26, "Minnesota", 27,
  "Mississippi", 28, "Missouri", 29, "Montana", 30, "Nebraska", 31, "Nevada", 32,
  "New Hampshire", 33, "New Jersey", 34, "New Mexico", 35, "New York", 36,
  "North Carolina", 37, "North Dakota", 38, "Ohio", 39, "Oklahoma", 40,
  "Oregon", 41, "Pennsylvania", 42, "Rhode Island", 44, "South Carolina", 45,
  "South Dakota", 46, "Tennessee", 47, "Texas", 48, "Utah", 49, "Vermont", 50,
  "Virginia", 51, "Washington", 53, "West Virginia", 54, "Wisconsin", 55, "Wyoming", 56
)

# 6️⃣ Unir CPS con shapefile
states <- left_join(states, state_cps, by = "NAME")

# 7️⃣ Exportar CSV final
output <- states %>%
  st_drop_geometry() %>%
  select(NAME, STUSPS, statecps, distance_to_texas_km)

write.csv(output, "distance_to_texas.csv", row.names = FALSE)

cat("✅ Archivo generado: distance_to_texas.csv\n")
