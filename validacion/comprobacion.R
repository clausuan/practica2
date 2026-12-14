# ==========================================================================
# comprobacion.R - Script maestro de validacion de epi2x2 en R
# Grupo: 2
# Integrantes (apellidos, nombre - usuario de GitHub):
#   - Suano Gil, Claudia - clausuan
#   - Robledillo Manotas, Daniel - danierobleman
#   - García de Paz, Paula Cristina - PaulaCristinaGDP
#   - Valero de Bartolomé, Claudia - claudv02
#   - Carmona García, Pablo - pcarmo04
#   - Sánchez Escobar, Sara - sasanc17
#
# Uso (paso 2 de 2):
#   1. Ejecutar antes comprobacion.do en Stata (genera resultados_Stata.csv).
#   2. Ejecutar este script completo (Source) con el directorio de trabajo en
#      LA MISMA CARPETA (Session > Set Working Directory > Choose Directory).
#
# Bloques:
#   Bloque 0. Instala epi2x2 desde GitHub (siempre la ultima version) y epiR.
#   Bloque 1. 19 escenarios de prueba               -> resultados_R.csv
#   Bloque 2. Comparacion R vs Stata a 4 decimales  -> comparacion_R_vs_Stata.csv
#   Bloque 3. Contraste con epiR::epi.tests()       -> validacion_externa_epiR.csv
# ==========================================================================

# --------------------------------------------------------------------------
# Bloque 0. Instalacion
# --------------------------------------------------------------------------
repos <- "https://cloud.r-project.org"
for (p in c("remotes", "epiR")) {
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = repos)
}
# force = TRUE: reinstala siempre desde GitHub, aunque haya una version local
remotes::install_github("clausuan/practica2", force = TRUE, upgrade = "never")
library(epi2x2)
library(epiR)
cat("epi2x2", as.character(packageVersion("epi2x2")),
    "| epiR", as.character(packageVersion("epiR")), "\n")

nombres <- c("sens", "sens_lb", "sens_ub", "spec", "spec_lb", "spec_ub",
             "ppv", "ppv_lb", "ppv_ub", "npv", "npv_lb", "npv_ub",
             "lr_pos", "lr_neg", "or", "or_lb", "or_ub", "youden")

# Extrae los 18 valores de un resultado de epi2x2() en el orden de 'nombres'
extraer <- function(res) {
  v <- function(i, col) res[[col]][res$indicador == i]
  c(v("sensibilidad", "estimador"),  v("sensibilidad", "ic_inf"),  v("sensibilidad", "ic_sup"),
    v("especificidad", "estimador"), v("especificidad", "ic_inf"), v("especificidad", "ic_sup"),
    v("vpp", "estimador"),           v("vpp", "ic_inf"),           v("vpp", "ic_sup"),
    v("vpn", "estimador"),           v("vpn", "ic_inf"),           v("vpn", "ic_sup"),
    v("lr_pos", "estimador"),        v("lr_neg", "estimador"),
    v("or", "estimador"),            v("or", "ic_inf"),            v("or", "ic_sup"),
    v("youden", "estimador"))
}

# --------------------------------------------------------------------------
# Bloque 1. Escenarios (los mismos que en comprobacion.do)
# --------------------------------------------------------------------------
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
    fila[] <- extraer(res)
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

cat("\n=== Bloque 1. Escenarios en R ===\n")
resumen <- salida[, c("id", "descripcion", "estado", "sens", "or", "youden")]
resumen[, c("sens", "or", "youden")] <- lapply(resumen[, c("sens", "or", "youden")], round, 4)
print(resumen, row.names = FALSE)

# --------------------------------------------------------------------------
# Bloque 2. Comparacion R vs Stata (redondeo a 4 decimales)
# --------------------------------------------------------------------------
cat("\n=== Bloque 2. Comparacion R vs Stata ===\n")
if (!file.exists("resultados_Stata.csv")) {
  cat("No se encuentra resultados_Stata.csv en", getwd(), "\n",
      "Ejecuta antes comprobacion.do en esta misma carpeta.\n")
} else {
  s <- read.csv("resultados_Stata.csv", na.strings = c("NA", "", "."),
                strip.white = TRUE, stringsAsFactors = FALSE)
  stopifnot(identical(as.numeric(salida$id), as.numeric(s$id)))

  comp <- do.call(rbind, lapply(seq_len(nrow(salida)), function(i) {
    a <- as.numeric(unlist(salida[i, nombres]))
    b <- as.numeric(unlist(s[i, nombres]))
    ambos_na <- is.na(a) & is.na(b)
    igual <- ambos_na | (!is.na(a) & !is.na(b) & round(a, 4) == round(b, 4))
    dif <- abs(a - b)
    data.frame(
      id = salida$id[i], descripcion = salida$descripcion[i],
      estado_R = salida$estado[i], estado_Stata = s$estado[i],
      n_comparados = length(nombres), n_coinciden = sum(igual),
      max_dif_abs = if (all(is.na(dif))) 0 else max(dif, na.rm = TRUE),
      stringsAsFactors = FALSE)
  }))
  # Se exige el mismo estado (ok / aviso / error) y los 18 valores iguales
  comp$veredicto <- ifelse(comp$estado_R == comp$estado_Stata &
                             comp$n_coinciden == comp$n_comparados,
                           "COINCIDE", "REVISAR")
  print(comp, row.names = FALSE)
  cat("\nEscenarios que coinciden:", sum(comp$veredicto == "COINCIDE"),
      "de", nrow(comp), "| diferencia maxima absoluta:",
      format(max(comp$max_dif_abs), digits = 3), "\n")
  write.csv(comp, "comparacion_R_vs_Stata.csv", row.names = FALSE)
}

# --------------------------------------------------------------------------
# Bloque 3. Validacion externa con epiR::epi.tests(method = "wilson")
#   Tablas 1-9: sin ceros. Tablas 10-13: una celda a cero cada una, para
#   contrastar tambien los casos limite.
# --------------------------------------------------------------------------
cat("\n=== Bloque 3. Validacion externa con epiR ===\n")
tablas <- list(
  c(11, 34, 2, 294), c(10, 10, 10, 10), c(1e6, 2e6, 3e6, 4e6),
  c(30, 10, 5, 100), c(3, 2, 1, 50),    c(200, 50, 40, 700),
  c(1, 1, 1, 1),     c(80, 20, 20, 80), c(5, 40, 15, 300),
  c(0, 5, 3, 10),    c(5, 0, 3, 10),    c(5, 3, 0, 10), c(5, 3, 2, 0)
)
necesarios <- c("se", "sp", "pv.pos", "pv.neg", "lr.pos", "lr.neg",
                "diag.or", "youden")

contrastar <- function(k) {
  tab <- tablas[[k]]
  mio <- suppressWarnings(extraer(epi2x2(tab[1], tab[2], tab[3], tab[4])))
  ref <- suppressWarnings(epi.tests(as.table(matrix(tab, nrow = 2, byrow = TRUE)),
                                    method = "wilson")$detail)
  faltan <- setdiff(necesarios, ref$statistic)
  if (length(faltan) > 0) stop("epi.tests no devuelve: ", paste(faltan, collapse = ", "))
  g <- function(st, col) ref[[col]][ref$statistic == st]
  epir <- c(g("se", "est"), g("se", "lower"), g("se", "upper"),
            g("sp", "est"), g("sp", "lower"), g("sp", "upper"),
            g("pv.pos", "est"), g("pv.pos", "lower"), g("pv.pos", "upper"),
            g("pv.neg", "est"), g("pv.neg", "lower"), g("pv.neg", "upper"),
            g("lr.pos", "est"), g("lr.neg", "est"),
            g("diag.or", "est"), g("diag.or", "lower"), g("diag.or", "upper"),
            g("youden", "est"))
  tipo <- ifelse(is.finite(mio) & is.finite(epir),
                 ifelse(round(mio, 4) == round(epir, 4), "coincide", "NO coincide"),
                 ifelse(is.na(mio) & !is.finite(epir), "ambos no definidos",
                        "difiere por decision de diseno"))
  data.frame(tabla = k, vp = tab[1], fp = tab[2], fn = tab[3], vn = tab[4],
             indicador = nombres, epi2x2 = mio, epiR = epir,
             dif_abs = abs(mio - epir), resultado = tipo,
             stringsAsFactors = FALSE)
}

detalle <- do.call(rbind, lapply(seq_along(tablas), contrastar))
write.csv(detalle, "validacion_externa_epiR.csv", row.names = FALSE)

cat("Recuento por tipo de resultado (", nrow(detalle), "comparaciones ):\n")
print(table(detalle$resultado))
cat("\nCasos que no son 'coincide' (revisar y explicar en la memoria):\n")
otros <- detalle[detalle$resultado != "coincide", ]
if (nrow(otros) == 0) cat("Ninguno\n") else print(otros, row.names = FALSE)

cat("\nArchivos guardados en", getwd(), ":\n",
    "resultados_R.csv, comparacion_R_vs_Stata.csv, validacion_externa_epiR.csv\n")
