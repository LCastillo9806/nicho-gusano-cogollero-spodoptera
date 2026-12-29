# Descarga registros de GBIF, esfuerzo de muestreo (todas las polillas Noctuidae) y clima.
suppressPackageStartupMessages({ library(terra); library(jsonlite) })
dir.create("datos/teselas", FALSE, TRUE); options(timeout = 40)
# GBIF a veces deja una conexión colgada: 40 s de límite, archivo temporal y reintentos
bajar <- function(url, f) for (k in 1:8) { if (file.exists(f)) return(invisible()); t <- paste0(f, ".tmp")
  ok <- tryCatch(download.file(url, t, mode = "wb", quiet = TRUE) == 0, error = \(e) FALSE, warning = \(w) FALSE)
  if (ok) file.rename(t, f) else { unlink(t); if (k == 8) stop("GBIF no respondió: ", url); Sys.sleep(2 * k) } }
CLAVE <- 5109855; FAMILIA <- 7015                       # Spodoptera frugiperda; Noctuidae

# 1. Registros de la especie, por continente y en páginas de 100 (con páginas largas GBIF corta algunas respuestas)
f <- "datos/spodoptera_gbif.csv"
if (!file.exists(f)) {
  u <- paste0("https://api.gbif.org/v1/occurrence/search?taxonKey=", CLAVE, "&hasCoordinate=true&hasGeospatialIssue=false&limit=%d&offset=%d&continent=%s")
  dir.create("datos/paginas", FALSE)
  cont <- c("AFRICA", "ASIA", "EUROPE", "OCEANIA", "SOUTH_AMERICA", "NORTH_AMERICA")
  pag <- unlist(lapply(cont, \(k) { n <- fromJSON(sprintf(u, 0L, 0L, k), simplifyVector = FALSE)$count
    of <- as.integer(seq(0, n - 1, 100)); q <- sprintf("datos/paginas/%s_%05d.json", k, of); Map(bajar, sprintf(u, 100L, of, k), q); q }))
  col <- c("key", "decimalLongitude", "decimalLatitude", "coordinateUncertaintyInMeters", "year", "month", "countryCode", "continent", "basisOfRecord", "datasetKey", "license")
  d <- do.call(rbind, lapply(pag, \(q) { r <- fromJSON(q, simplifyVector = FALSE)$results
    as.data.frame(setNames(lapply(col, \(k) sapply(r, \(z) { v <- z[[k]]; if (is.null(v)) NA else v })), col)) }))
  d <- d[!duplicated(d$key), ]
  write.csv(d, f, row.names = FALSE); cat("registros:", nrow(d), "\n")
}
# 2. Esfuerzo: número de registros de Noctuidae por celda, desde los mapas de densidad de GBIF
tes <- expand.grid(x = 0:15, y = 0:7); tes$f <- sprintf("datos/teselas/%d_%d.pbf", tes$x, tes$y)
invisible(Map(bajar, sprintf("https://api.gbif.org/v2/map/occurrence/density/3/%d/%d.mvt?taxonKey=%d&srs=EPSG:4326", tes$x, tes$y, FAMILIA), tes$f))
# 3. Clima actual de WorldClim 2.1 a 10 minutos
if (!file.exists("datos/climate/wc2.1_10m/wc2.1_10m_bio_19.tif")) geodata::worldclim_global("bio", 10, "datos")
# 4. Registros por mes y franja de latitud en Norteamérica, de la especie y de todas las Noctuidae
f <- "datos/meses_latitud.csv"
if (!file.exists(f)) {
  fr <- list("25-29° N" = "25,29", "29-35° N" = "29,35", "35-40° N" = "35,40", "40-50° N" = "40,50"); dir.create("datos/meses", FALSE)
  r <- do.call(rbind, lapply(names(fr), \(b) do.call(rbind, lapply(c(CLAVE, FAMILIA), \(k) { q <- sprintf("datos/meses/%d_%s.json", k, sub(",", "_", fr[[b]]))
    bajar(sprintf("https://api.gbif.org/v1/occurrence/search?taxonKey=%d&decimalLatitude=%s&decimalLongitude=-130,-60&hasGeospatialIssue=false&limit=0&facet=month&facetLimit=12", k, fr[[b]]), q)
    z <- fromJSON(q)$facets$counts[[1]]; data.frame(franja = b, taxon = if (k == CLAVE) "especie" else "familia", mes = as.integer(z$name), n = z$count) }))))
  write.csv(r, f, row.names = FALSE)
}
