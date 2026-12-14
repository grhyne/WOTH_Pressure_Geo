###
# See https://raphaelnussbaumer.com/GeoPressureManual/geopressuretemplate-workflow.html
###

library(GeoPressureR)
library(tidyverse)

## OPTION 1: Run workflow step-by-step for a single tag
id <- "CV019" # Run a single tag
geopressuretemplate_config(id)
tag <- geopressuretemplate_tag(id)
graph <- geopressuretemplate_graph(id)
geopressuretemplate_pressurepath(id)



geopressureviz("CV019")








## RUN THROUGH GEOPRESSURER

#Create a tag
tag <- tag_create(id = "CV019")
#Plot raw pressure data
plot(tag, type = "pressure")
#Manually label pressure data using the Trainset Shiny App
#trainset(tag)
#Read labelled file and adjust tag table
tag <- tag_label_read(tag)
knitr::kable(head(tag$pressure))
#Identify stationary periods
tag <- tag_label_stap(tag, quiet = TRUE)
knitr::kable(head(tag$stap))
plot(tag, type = "pressure")
#Define mapping parameters
tag <- tag_set_map(
  tag,
  extent = c(-100, -75, 2, 36), # coordinates of the map to request (W, E, S, N)
  scale = 4, # request on a 1/2=0.5° grid, coarse, but fast
  known = data.frame(
    stap_id = c(1, -1),
    known_lat = 33.89285,
    known_lon = -83.36408
  )
)
#Compute mismatch maps
tag <- geopressure_map_mismatch(
  tag,
  max_sample = 100,
  margin = 20,
  thr_mask = 0.95,
  quiet = TRUE
)
plot(tag, type = "map_pressure_mse")
#Compute likelihood maps
tag <- geopressure_map_likelihood(
  tag,
  sd = 0.5,
  log_linear_pooling_weight = \(n) 4 * log(n) / n
)
plot(tag$map_pressure)
#Create the graph
graph <- graph_create(
  tag,
  thr_likelihood = 0.90,
  thr_gs = 100, # km/h
  quiet = TRUE
)
#Set movement model
graph <- graph_set_movement(
  graph,
  method = "gamma",
  shape = 7,
  scale = 7,
  low_speed_fix = 15
)
#Produce most likely graph
path_most_likely <- graph_most_likely(graph, quiet = TRUE)
knitr::kable(head(path_most_likely, 3))
plot_path(path_most_likely)
#Produce marginal probability map
marginal <- graph_marginal(graph, quiet = TRUE)
plot(marginal, path = path_most_likely)
#Produce simulated paths
path_simulation <- graph_simulation(
  graph,
  nj = 10, # Number of simulation
  quiet = TRUE
)
plot_path(path_simulation, plot_leaflet = FALSE)
#Save key objects
param <- graph$param
save(
  param,
  tag,
  # graph, # format(object.size(graph), units = "MB")
  path_most_likely,
  path_simulation,
  marginal,
  file = "./data/interim/CV019.RData"
)
#Set wind data key
ecmwfr::wf_set_key("72144268-e78b-4232-9797-4afad84b7860")
#Download wind data
tag_download_wind(
  tag,
  variable = c("u_component_of_wind", "v_component_of_wind", "temperature")
)
#Add wind to graph
graph <- graph_add_wind(graph, pressure = tag$pressure, quiet = TRUE)
#Search morphological information for species
bird <- bird_create("Hylocichla mustelina")
#Define movement model
graph <- graph_set_movement(
  graph,
  method = "power",
  bird = bird,
  power2prob = \(power) (1 / power)^3,
  low_speed_fix = 15
)
plot_graph_movement(graph)
#Create new products
path_most_likely <- graph_most_likely(graph, quiet = TRUE)
marginal <- graph_marginal(graph, quiet = TRUE)
path_simulation <- graph_simulation(graph, nj = 10, quiet = TRUE)
plot(marginal, path = path_most_likely)
plot_path(path_simulation, plot_leaflet = FALSE)
#Extract flight information
edge_simulation <- path2edge(path_simulation, graph)
edge_most_likely <- path2edge(path_most_likely, graph)
knitr::kable(head(edge_most_likely, 3), digits = 1)
#Visualize airspeed distribution
plot_graph_movement(graph) +
  geom_histogram(
    data = data.frame(as = abs(edge_simulation$gs - edge_simulation$ws)),
    aes(x = as, y = after_stat(count) / sum(after_stat(count))),
    color = "black",
    fill = NA,
    bins = 100
  )

#GeoPressureViz
geopressureviz("CV019")

#Save data
param <- graph$param
save(
  param,
  tag,
  graph,
  path_most_likely,
  path_simulation,
  marginal,
  edge_simulation,
  edge_most_likely,
  file = "./data/interim/CV019.RData"
)


#GeoLocatoR Data Package
#remotes::install_github("GeoPressure/GeoLocatoR")
library(GeoLocatoR)

pkg <- read_geopressuretemplate()
print(pkg)

#Complete tags and observations
write.csv(tags(pkg), file = "data/tags.csv", row.names = FALSE)
write.csv(observations(pkg), file = "data/observations.csv", row.names = FALSE)

#Rebuild and validate
pkg <- read_geopressuretemplate()
validate_gldp(pkg)

plot(pkg, "ring")
plot(pkg, "coverage")
plot(pkg, "map")

write_gldp(pkg, "data/datapackage")


keyring::key_set("grhyne")
pkg <- read_zenodo(
  "10.5281/zenodo.25097370",
  draft = TRUE, # Draft record
  sandbox = TRUE # Remove if using production Zenodo
)

validate_gldp(pkg)







