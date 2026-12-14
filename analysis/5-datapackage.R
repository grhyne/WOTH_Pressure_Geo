library(GeoLocatoR)
library(zen4R)
library(frictionless)

## Publish Data Package
# Introduction: hhttps://raphaelnussbaumer.com/GeoPressureManual/geolocator-intro.html
# Detailed instruction: https://raphaelnussbaumer.com/GeoPressureManual/geolocator-create.html


#GeoLocatoR Data Package
#remotes::install_github("GeoPressure/GeoLocatoR")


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
