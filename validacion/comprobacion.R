
# ==========================================================================
# comprobacion.R - Validacion de epi2x2 en R (19 escenarios)
# Grupo: 2
# Integrantes (apellidos, nombre - usuario de GitHub):
#   - Suano Gil, Claudia - clausuan
#   - Robledillo Manotas, Daniel - danierobleman
#   - García de Paz, Paula Cristina - paulacga
#   - Valero de Bartolomé, Claudia - claudv02
#   - Carmona García, Pablo - pcarmo04
#   - Sánchez Escobar, Sara - sasanc17
# Uso: ejecutar el script completo. Instala el paquete desde GitHub si falta,
# corre los escenarios y guarda resultados_R.csv en el directorio de trabajo.
# ==========================================================================


if (!requireNamespace("epi2x2", quietly = TRUE)) {
  if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
  remotes::install_github("clausuan/practica2")
}
library(epi2x2)

# Escenarios (los mismos que en comprobacion.do y escenarios.csv)
escenarios <- list(
  list(id = 1,  desc = "caso_clinico_comun",  args = list(11, 34, 2, 294)),
  list(id = 2,  desc = "vp_cero",             args = list(0, 5, 3, 10)),
  list(id = 3,  desc = "fp_cero",             args = list(5, 0, 3, 10)),
  list(id = 4,  desc = "fn_cero",             args = list(5, 3, 0, 10)),
  list(id = 5,  desc = "vn_cero",             args = list(5, 3, 2, 0)),
  list(id = 6,  desc = "tabla_vacia",         args = list(0, 0, 0, 0)),
  list(id = 7,  desc = "negativo",            args = list(-1, 3, 2, 10)),
  list(id = 8,  desc = "no_entero",           args = list(1.5, 3, 2, 10)),
  list(id = 9,  desc = "perdido",             args = list(NA, 3, 2, 10)),
  list(id = 10, desc = "texto",               args = list("abc", 3, 2, 10)),
  list(id = 11, desc = "balanceada",          args = list(10, 10, 10, 10)),
  list(id = 12, desc = "recuentos_grandes",   args = list(1e6, 2e6, 3e6, 4e6)),
  list(id = 13, desc = "sens_no_definida",    args = list(0, 5, 0, 10)),
  list(id = 14, desc = "spec_no_definida",    args = list(5, 0, 3, 0)),
  list(id = 15, desc = "vpp_no_definido",     args = list(0, 0, 3, 10)),
  list(id = 16, desc = "vpn_no_definido",     args = list(5, 3, 0, 0)),
  list(id = 17, desc = "nivel_90",            args = list(11, 34, 2, 294, conf_level = 0.90)),
  list(id = 18, desc = "nivel_invalido",      args = list(11, 34, 2, 294, conf_level = 1.5)),
  # En R se pasa un vector en vp; en Stata, solo 3 recuentos (ver comprobacion.do)
  list(id = 19, desc = "argumento_mal_formado", args = list(c(11, 12), 34, 2, 294))
)

nombres <- c("sens", "sens_lb", "sens_ub", "spec", "spec_lb", "spec_ub",
             "ppv", "ppv_lb", "ppv_ub", "npv", "npv_lb", "npv_ub",
             "lr_pos", "lr_neg", "or", "or_lb", "or_ub", "youden")

ejecutar <- function(e) {
  aviso <- NA_character_
  res <- tryCatch(
    withCallingHandlers(
      do.call(epi2x2, e$args),
      warning = function(w) {
        aviso <<- conditionMessage(w)
        invokeRestart("muffleWarning")
      }),
    error = function(err) err)

  fila <- setNames(rep(NA_real_, length(nombres)), nombres)
  if (inherits(res, "error")) {
    estado <- "error"
    mensaje <- conditionMessage(res)
  } else {
    estado <- if (is.na(aviso)) "ok" else "aviso"
    mensaje <- aviso
    v <- function(i, col) res[[col]][res$indicador == i]
    fila[] <- c(
      v("sensibilidad", "estimador"),   v("sensibilidad", "ic_inf"),   v("sensibilidad", "ic_sup"),
      v("especificidad", "estimador"),  v("especificidad", "ic_inf"),  v("especificidad", "ic_sup"),
      v("vpp", "estimador"),            v("vpp", "ic_inf"),            v("vpp", "ic_sup"),
      v("vpn", "estimador"),            v("vpn", "ic_inf"),            v("vpn", "ic_sup"),
      v("lr_pos", "estimador"),         v("lr_neg", "estimador"),
      v("or", "estimador"),             v("or", "ic_inf"),             v("or", "ic_sup"),
      v("youden", "estimador"))
  }
  txt <- function(x) paste(as.character(x), collapse = " ")
  data.frame(id = e$id, descripcion = e$desc,
             vp = txt(e$args[[1]]), fp = txt(e$args[[2]]),
             fn = txt(e$args[[3]]), vn = txt(e$args[[4]]),
             estado = estado, mensaje = mensaje, t(fila),
             stringsAsFactors = FALSE, row.names = NULL)
}

salida <- do.call(rbind, lapply(escenarios, ejecutar))
write.csv(salida, "resultados_R.csv", row.names = FALSE, na = "")

cat("\n=== Resumen de escenarios (R) ===\n")
resumen <- salida[, c("id", "descripcion", "estado", "mensaje", "sens", "or", "youden")]
resumen[, c("sens", "or", "youden")] <- lapply(resumen[, c("sens", "or", "youden")], round, 4)
print(resumen, row.names = FALSE)
cat("\nResultados completos guardados en resultados_R.csv\n")
