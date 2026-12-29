# Mapas del modelo final y resumen por país. Se señala dónde el clima queda fuera de lo visto al ajustar.
source("R/00_config.R"); z <- readRDS("datos/modelos.rds"); bio <- clima(VARS); u <- read.csv("resultados/presencias_celdas.csv")
r <- rast(lapply(names(z$mod), \(j) { p <- predict(bio, z$mod[[j]], type = "cloglog", clamp = TRUE, na.rm = TRUE); names(p) <- j; p })); names(r) <- c("todos", "residentes")
v <- rbind(extract(bio, u$celda[u$region == "America" & !u$migrante]), extract(bio, z$fondo)); q <- apply(v, 2, range, na.rm = TRUE)
fuera <- sum(rast(lapply(VARS, \(k) bio[[k]] < q[1, k] | bio[[k]] > q[2, k]))) > 0; names(fuera) <- "fuera"
writeRaster(c(r, fuera), "resultados/idoneidad.tif", overwrite = TRUE, datatype = "FLT4S")   # sin datatype, la capa lógica haría guardar enteros
stopifnot(global(rast("resultados/idoneidad.tif")$residentes, "max", na.rm = TRUE)[1, 1] > .5, abs(global(rast("resultados/idoneidad.tif")$residentes - r$residentes, "mean", na.rm = TRUE)[1, 1]) < 1e-6)
km <- cellSize(r[[1]], unit = "km")
m <- st_as_sf(rnaturalearth::ne_countries(scale = 50, returnclass = "sf")); tab <- extract(c(r, km), vect(m[, "name_es"]), ID = TRUE); names(tab)[4] <- "km2"; tab <- tab[!is.na(tab$residentes), ]
um <- unname(z$umbral[["Solo residentes"]])
p <- do.call(rbind, lapply(split(tab, tab$ID), \(k) data.frame(pais = m$name_es[k$ID[1]], continente = m$continent[k$ID[1]], km2 = sum(k$km2), idoneidad = weighted.mean(k$residentes, k$km2), pct_apto = 100 * sum(k$km2[k$residentes >= um]) / sum(k$km2))))
p <- p[order(-p$idoneidad), ]; escribir(p, "paises.csv"); g <- p[p$km2 > 50000, ]; print(head(g, 15), row.names = FALSE, digits = 3); print(g[g$pais %in% c("Colombia", "Estados Unidos", "España"), ]); cat("puesto de Colombia:", which(g$pais == "Colombia"), "de", nrow(g), "\n")
cat("tierra fuera del clima visto (%):", 100 * global(fuera, "mean", na.rm = TRUE)[1, 1], "\n")
# Colombia por altitud: la idoneidad cae en la cordillera
co <- m[m$name_es == "Colombia", ]; k <- mask(crop(c(r$residentes, clima("bio1"), km), vect(co)), vect(co)); k <- na.omit(as.data.frame(k)); names(k) <- c("idon", "temp", "km2")
k$clase <- cut(k$temp, c(-Inf, 12, 17, 24, Inf), c("Fría, menos de 12 °C", "12 a 17 °C", "17 a 24 °C", "Cálida, más de 24 °C")); w <- do.call(rbind, lapply(split(k, k$clase), \(x) data.frame(clase = x$clase[1], km2 = sum(x$km2), idoneidad = weighted.mean(x$idon, x$km2), pct_apto = 100 * sum(x$km2[x$idon >= um]) / sum(x$km2)))); escribir(w, "colombia_temperatura.csv"); print(w)
# Curvas de respuesta
s <- do.call(rbind, lapply(VARS, \(n) { x <- as.data.frame(t(colMeans(extract(bio, u$celda[u$region == "America" & !u$migrante]), na.rm = TRUE)))[rep(1, 100), ]; x[[n]] <- seq(q[1, n], q[2, n], length.out = 100)
  do.call(rbind, lapply(names(z$mod), \(j) data.frame(modelo = j, variable = n, x = x[[n]], y = as.vector(predict(z$mod[[j]], x, type = "cloglog"))))) })); escribir(s, "respuesta.csv")
# ¿Gana el modelo a una regla simple? Prueba en la zona invadida, con remuestreo por bloques de 10 grados
esf <- rast("datos/esfuerzo.tif"); ok <- !is.na(sum(bio)); set.seed(SEMILLA)
ia <- u$celda[u$region == "Invadida"]; ia <- ia[!is.na(extract(bio, ia)[, 1]) & extract(ok, ia)[, 1] == 1]; fi <- setdiff(which(!is.na(values(esf)) & values(ok) == 1), u$celda); fi <- fi[xFromCell(bio, fi) >= -30]
cel <- c(ia, fi); y <- rep(1:0, c(length(ia), length(fi))); la <- abs(yFromCell(bio, cel)); bl <- paste(floor(xFromCell(bio, cel) / 10), floor(yFromCell(bio, cel) / 10))
X <- cbind("Modelo, solo residentes" = extract(r$residentes, cel)[, 1], "Modelo, todos los registros" = extract(r$todos, cel)[, 1], "Solo temperatura mínima (bio6)" = extract(bio$bio6, cel)[, 1], "Solo cercanía al ecuador" = -la)
ev <- \(i) apply(X[i, ], 2, \(k) auc(k[y[i] == 1], k[y[i] == 0]))
reglas <- do.call(rbind, lapply(c(90, 35), \(L) { i <- which(la < L); s <- split(i, bl[i]); o <- ev(i); B <- replicate(400, ev(unlist(s[sample(length(s), replace = TRUE)], use.names = FALSE))); D <- B[1, ] - t(B)
  data.frame(zona = if (L == 90) "Toda" else "Menos de 35° de latitud", regla = colnames(X), auc = o, inf = apply(B, 1, quantile, .025), sup = apply(B, 1, quantile, .975), ventaja_residentes = o[1] - o, v_inf = apply(D, 2, quantile, .025), v_sup = apply(D, 2, quantile, .975), n = sum(y[i]), fondo = sum(1 - y[i])) }))
escribir(reglas, "reglas_simples.csv"); print(reglas, row.names = FALSE, digits = 3)
