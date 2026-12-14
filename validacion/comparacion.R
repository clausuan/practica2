# ==========================================================================
# comparacion.R - Comparacion de resultados R vs Stata (4 decimales)
# Grupo: 2
# Integrantes (apellidos, nombre - usuario de GitHub):
#   - Suano Gil, Claudia - clausuan
#   - Robledillo Manotas, Daniel - danierobleman
#   - García de Paz, Paula Cristina - paulacga
#   - Valero de Bartolomé, Claudia - claudv02
#   - Carmona García, Pablo - pcarmo04
#   - Sánchez Escobar, Sara - sasanc17
# Requisito: haber ejecutado antes comprobacion.R y comprobacion.do, que
# generan resultados_R.csv y resultados_Stata.csv en esta misma carpeta.
# ==========================================================================

leer <- function(f) {
  read.csv(f, na.strings = c("NA", "", "."), strip.white = TRUE,
           stringsAsFactors = FALSE)
}
r <- leer("resultados_R.csv")
s <- leer("resultados_Stata.csv")
stopifnot(identical(r$id, s$id))

cols <- c("sens", "sens_lb", "sens_ub", "spec", "spec_lb", "spec_ub",
          "ppv", "ppv_lb", "ppv_ub", "npv", "npv_lb", "npv_ub",
          "lr_pos", "lr_neg", "or", "or_lb", "or_ub", "youden")

res <- do.call(rbind, lapply(seq_len(nrow(r)), function(i) {
  a <- as.numeric(unlist(r[i, cols]))
  b <- as.numeric(unlist(s[i, cols]))
  ambos_na <- is.na(a) & is.na(b)
  igual <- ambos_na | (!is.na(a) & !is.na(b) & round(a, 4) == round(b, 4))
  dif <- ifelse(ambos_na, 0, abs(a - b))
  data.frame(
    id = r$id[i], descripcion = r$descripcion[i],
    estado_R = ifelse(r$estado[i] == "error", "error", "calculado"),
    estado_Stata = ifelse(s$estado[i] == "error", "error", "calculado"),
    n_comparados = length(cols), n_coinciden = sum(igual),
    max_dif_abs = suppressWarnings(max(dif, na.rm = TRUE)),
    stringsAsFactors = FALSE)
}))
res$veredicto <- ifelse(res$estado_R == res$estado_Stata &
                          res$n_coinciden == res$n_comparados,
                        "COINCIDE", "REVISAR")

cat("\n=== Comparacion R vs Stata (redondeo a 4 decimales) ===\n")
print(res, row.names = FALSE)
cat("\nEscenarios que coinciden:", sum(res$veredicto == "COINCIDE"),
    "de", nrow(res), "\n")
write.csv(res, "comparacion_R_vs_Stata.csv", row.names = FALSE)
