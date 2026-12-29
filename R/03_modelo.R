# 1) Por qué el AUC de 2022 era engañoso. 2) Modelos con validación espacial. 3) Prueba en la zona invadida.
source("R/00_config.R"); library(parallel); set.seed(SEMILLA)
bio <- clima(); u <- read.csv("resultados/presencias_celdas.csv"); esf <- rast("datos/esfuerzo.tif")
am <- u[u$region == "America", ]; res <- am[!am$migrante, ]; inv <- u[u$region == "Invadida", ]
val <- function(cel, v = VARS) extract(bio[[v]], cel)
# --- 1. Repetir la evaluación de 2022: fondo solo en un recuadro del noroccidente de Sudamérica
caja <- cells(bio[[1]], ext(-80, -72, -7, 13)); caja <- caja[!is.na(extract(bio[[1]], caja)[, 1])]; caja <- sample(caja, min(1000, length(caja)))
g <- sample(rep_len(1:5, nrow(am))); gb <- sample(rep_len(1:5, length(caja)))
dd <- rbind(val(am$celda[g != 1]), val(caja[gb != 1])); m0 <- maxnet(rep(1:0, c(sum(g != 1), sum(gb != 1))), dd, maxnet.formula(rep(1:0, c(sum(g != 1), sum(gb != 1))), dd, "lq"))
pr <- \(m, z) as.vector(predict(m, as.data.frame(z), type = "cloglog"))
lat <- \(cel) abs(yFromCell(bio, cel))
r1 <- data.frame(regla = c("Publicado en 2022 (Maxent)", "Repetición: MaxEnt con clima", "Solo la latitud, sin modelo"),
  auc = c(0.9822965, auc(pr(m0, val(am$celda[g == 1])), pr(m0, val(caja[gb == 1]))), auc(lat(am$celda[g == 1]), lat(caja[gb == 1])))); escribir(r1, "auc_2022.csv"); print(r1)
# --- 2. Modelos: fondo = celdas donde alguien registró polillas Noctuidae (mismo sesgo que la especie)
todas <- which(!is.na(values(esf))); lon <- xFromCell(esf, todas); con <- !is.na(rowSums(val(todas)))
fa <- todas[lon < -30 & con]; fa <- setdiff(fa, am$celda); fondo <- sample(fa, min(5000, length(fa)))
fi <- todas[lon >= -30 & con]; fi <- setdiff(fi, inv$celda)
inv <- inv[!is.na(rowSums(val(inv$celda))), ]
bloque <- \(cel, t = 10) { b <- paste(floor(xFromCell(bio, cel) / t), floor(yFromCell(bio, cel) / t)); b }
juegos <- list("Todos los registros" = am$celda, "Solo residentes" = res$celda)
cfg <- expand.grid(f = 1:5, j = names(juegos), fc = c("lqh", "lq"), rm = c(1, 2, 4), stringsAsFactors = FALSE)
DAT <- lapply(juegos, \(P) { P <- P[!is.na(rowSums(val(P)))]; bl <- sort(unique(c(bloque(P), bloque(fondo)))); set.seed(SEMILLA)
  k <- setNames(sample(rep_len(1:5, length(bl))), bl); list(VP = as.matrix(val(P)), kp = unname(k[bloque(P)]), VB = as.matrix(val(fondo)), kb = unname(k[bloque(fondo)])) })
cl <- makeCluster(min(10, max(1, detectCores() - 2))); invisible(clusterEvalQ(cl, library(maxnet))); clusterExport(cl, c("DAT", "cfg", "pr", "auc", "umbral10"))
part <- do.call(rbind, parLapplyLB(cl, seq_len(nrow(cfg)), \(i) { D <- DAT[[cfg$j[i]]]; f <- cfg$f[i]
  y <- rep(1:0, c(sum(D$kp != f), sum(D$kb != f))); x <- as.data.frame(rbind(D$VP[D$kp != f, ], D$VB[D$kb != f, ])); m <- maxnet(y, x, maxnet.formula(y, x, cfg$fc[i]), regmult = cfg$rm[i]); pp <- pr(m, D$VP[D$kp == f, ])
  data.frame(cfg[i, ], n = nrow(D$VP), auc = auc(pp, pr(m, D$VB[D$kb == f, ])), om = mean(pp < umbral10(pr(m, D$VP[D$kp != f, ])))) }, chunk.size = 1))
stopCluster(cl); cv <- do.call(rbind, lapply(split(part, list(part$j, part$fc, part$rm)), \(z) data.frame(z[1, c("j", "fc", "rm", "n")], auc = mean(z$auc), auc_de = sd(z$auc), omision10 = mean(z$om)))); escribir(cv, "validacion_modelos.csv"); print(cv, digits = 3)
# --- 3. Modelo final de cada juego y prueba en África, Asia y Oceanía
esc <- lapply(split(cv, cv$j), \(z) z[which.max(z$auc), ]); mod <- list(); r3 <- list()
for (j in names(juegos)) { P <- juegos[[j]]; P <- P[!is.na(rowSums(val(P)))]; y <- rep(1:0, c(length(P), length(fondo))); x <- rbind(val(P), val(fondo)); m <- maxnet(y, x, maxnet.formula(y, x, esc[[j]]$fc), regmult = esc[[j]]$rm)
  mod[[j]] <- m; t10 <- umbral10(pr(m, val(P))); pi <- pr(m, val(inv$celda)); pb <- pr(m, val(fi))
  bo <- replicate(500, auc(sample(pi, replace = TRUE), pb))
  # fondo solo tropical y subtropical, para no premiar por descartar Europa y Siberia
  tr <- abs(yFromCell(bio, fi)) < 35; ti <- abs(inv$y) < 35
  r3[[j]] <- data.frame(modelo = j, fc = esc[[j]]$fc, rm = esc[[j]]$rm, auc_cv = esc[[j]]$auc, auc_de = esc[[j]]$auc_de, umbral = t10, n_invadida = length(pi), auc_invadida = auc(pi, pb), inf = quantile(bo, .025), sup = quantile(bo, .975),
    auc_tropical = auc(pi[ti], pb[tr]), n_fondo_tropical = sum(tr), pct_sobre_umbral = 100 * mean(pi >= t10), pct_fondo_sobre_umbral = 100 * mean(pb >= t10)) }
r3 <- do.call(rbind, r3); escribir(r3, "prueba_invadida.csv"); print(t(r3)); saveRDS(list(mod = mod, umbral = setNames(r3$umbral, r3$modelo), fondo = fondo), "datos/modelos.rds")
cv0 <- cor(val(fondo)); print(round(cv0, 2))
