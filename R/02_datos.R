# Limpieza de registros, esfuerzo de muestreo y estacionalidad.
source("R/00_config.R"); bio <- clima(); base <- bio[[1]]
d <- read.csv("datos/spodoptera_gbif.csv"); paso <- c(descargados = nrow(d))
d <- d[!d$basisOfRecord %in% c("FOSSIL_SPECIMEN", "LIVING_SPECIMEN"), ]
d <- d[is.na(d$coordinateUncertaintyInMeters) | d$coordinateUncertaintyInMeters <= 20000, ]; paso["incertidumbre hasta 20 km"] <- nrow(d)
d <- d[!(d$decimalLongitude == 0 & d$decimalLatitude == 0) & d$decimalLatitude != round(d$decimalLatitude) | d$decimalLongitude != round(d$decimalLongitude), ]; paso["sin coordenadas enteras"] <- nrow(d)
xy <- cbind(d$decimalLongitude, d$decimalLatitude); d$celda <- cellFromXY(base, xy); ok <- !is.na(d$celda); ok[ok] <- !is.na(extract(base, d$celda[ok])[, 1])
d <- d[ok, ]; paso["en tierra con clima"] <- nrow(d)
d$region <- ifelse(d$continent %in% c("NORTH_AMERICA", "SOUTH_AMERICA"), "America", ifelse(d$continent %in% c("AFRICA", "ASIA", "OCEANIA", "EUROPE"), "Invadida", NA))
d$region[is.na(d$region)] <- ifelse(d$decimalLongitude[is.na(d$region)] < -30, "America", "Invadida")
d$migrante <- d$region == "America" & d$decimalLatitude > LIMITE_N
# Estacionalidad en Norteamérica: latitud de los registros por mes
n <- d[d$region == "America" & d$decimalLatitude > 15 & !is.na(d$month), ]
e <- do.call(rbind, lapply(1:12, \(m) { l <- n$decimalLatitude[n$month == m]; data.frame(mes = m, n = length(l), mediana = median(l), p90 = quantile(l, .9, names = FALSE), n_norte = sum(l > LIMITE_N), pct_norte = 100 * mean(l > LIMITE_N)) }))
escribir(e, "estacionalidad.csv"); print(e, digits = 3)
u <- d[!duplicated(d$celda), c("celda", "region", "migrante", "decimalLongitude", "decimalLatitude")]; u[, 4:5] <- xyFromCell(base, u$celda); names(u)[4:5] <- c("x", "y")
paso["celdas distintas"] <- nrow(u); paso["  América, al sur de 29° N"] <- sum(u$region == "America" & !u$migrante); paso["  América, al norte de 29° N"] <- sum(u$migrante); paso["  zona invadida"] <- sum(u$region == "Invadida")
escribir(data.frame(paso = names(paso), n = paso), "depuracion.csv"); print(paso)
escribir(u, "presencias_celdas.csv"); write.csv(n[, c("month", "decimalLatitude")], "datos/latitud_mes.csv", row.names = FALSE)
# Esfuerzo: registros de Noctuidae por celda (teselas de 22,5 grados con 512 divisiones)
esf <- do.call(rbind, lapply(list.files("datos/teselas", "pbf$", full.names = TRUE), \(f) { if (file.size(f) < 50) return(NULL)
  k <- as.integer(strsplit(sub(".pbf", "", basename(f)), "_")[[1]]); q <- tryCatch(suppressMessages(suppressWarnings(st_read(f, quiet = TRUE))), error = \(e) NULL); if (is.null(q) || !nrow(q)) return(NULL)
  c0 <- st_coordinates(q); data.frame(x = -180 + 22.5 * (k[1] + (c0[, 1] + .5) / 512), y = 90 - 22.5 * (k[2] + 1 - (c0[, 2] - .5) / 512), n = q$total) }))
r <- rasterize(as.matrix(esf[, 1:2]), base, values = esf$n, fun = sum); r <- mask(r, base); names(r) <- "n"; writeRaster(r, "datos/esfuerzo.tif", overwrite = TRUE)
cat("registros de Noctuidae:", sum(esf$n), " en tierra:", global(r, "sum", na.rm = TRUE)[1, 1], " celdas:", global(!is.na(r), "sum")[1, 1], "\n")
cat("presencias con esfuerzo registrado:", mean(!is.na(extract(r, u$celda)[, 1])), "\n")   # comprueba la georreferencia
