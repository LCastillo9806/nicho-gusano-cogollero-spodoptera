# Parámetros comunes.
suppressPackageStartupMessages({ library(terra); library(sf); library(maxnet) })
SEMILLA <- 2026; VARS <- c("bio5", "bio6", "bio13", "bio15")
NOMV <- c(bio5 = "Temperatura máxima del mes más cálido", bio6 = "Temperatura mínima del mes más frío", bio13 = "Lluvia del mes más lluvioso", bio15 = "Estacionalidad de la lluvia")
LIMITE_N <- 29                          # al norte, en EE. UU. y Canadá, los inviernos matan a la plaga (Garcia et al. 2018)
clima <- function(v = paste0("bio", 1:19)) { r <- rast(sprintf("datos/climate/wc2.1_10m/wc2.1_10m_bio_%s.tif", sub("bio", "", v))); names(r) <- v; crop(r, ext(-180, 180, -60, 75)) }
escribir <- function(x, f) write.csv(x, file.path("resultados", f), row.names = FALSE)
auc <- function(p, b) { r <- rank(c(p, b)); (sum(r[seq_along(p)]) - length(p) * (length(p) + 1) / 2) / (length(p) * as.numeric(length(b))) }
umbral10 <- function(p) unname(quantile(p, .10))
