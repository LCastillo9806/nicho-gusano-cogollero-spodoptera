# Ejecuta el análisis completo, cada paso en su propio proceso de R.
# Antes: Rscript R/01_descarga.R
rscript <- file.path(R.home("bin"), "Rscript")
dir.create("resultados", FALSE); dir.create("figuras", FALSE)
for (s in c("02_datos", "03_modelo", "04_prediccion", "05_figuras")) {
  cat("\n==", s, "\n")
  if (system2(rscript, file.path("R", paste0(s, ".R"))) != 0) stop("Falló ", s, ".R")
}
