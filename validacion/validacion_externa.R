# ==========================================================================
# validacion_externa.R - Contraste de epi2x2 con epiR::epi.tests()
# Grupo: 2
# Integrantes (apellidos, nombre - usuario de GitHub):
#   - Suano Gil, Claudia - clausuan
#   - Robledillo Manotas, Daniel - danierobleman
#   - García de Paz, Paula Cristina - paulacga
#   - Valero de Bartolomé, Claudia - claudv02
#   - Carmona García, Pablo - pcarmo04
#   - Sánchez Escobar, Sara - sasanc17
# Referencia externa: paquete epiR (epi.tests, method = "wilson").
# Guarda validacion_externa_epiR.csv en el directorio de trabajo.
# ==========================================================================

library(epiR)
library(epi2x2)
cat("epiR", as.character(packageVersion("epiR")), "\n")

# Tablas (vp, fp, fn, vn); la primera es el caso clinico comun
tablas <- list(
  c(11, 34, 2, 294),
  c(10, 10, 10, 10),
  c(1e6, 2e6, 3e6, 4e6),
  c(30, 10, 5, 100),
  c(3, 2, 1, 50),
  c(200, 50, 40, 700),
  c(1, 1, 1, 1),
  c(80, 20, 20, 80),
  c(5, 40, 15, 300)
)

necesarios <- c("se", "sp", "pv.pos", "pv.neg", "lr.pos", "lr.neg",
                "diag.or", "youden")

comparar <- function(k) {
  tab <- tablas[[k]]
  mio <- epi2x2(tab[1], tab[2], tab[3], tab[4])
  ref <- epi.tests(as.table(matrix(tab, nrow = 2, byrow = TRUE)),
                   method = "wilson")$detail
  faltan <- setdiff(necesarios, ref$statistic)
  if (length(faltan) > 0) {
    stop("epi.tests no devuelve: ", paste(faltan, collapse = ", "),
         ". Disponibles: ", paste(ref$statistic, collapse = ", "))
  }
  m <- function(ind, col) mio[[col]][mio$indicador == ind]
  g <- function(st, col) ref[[col]][ref$statistic == st]
  data.frame(
    tabla = k, vp = tab[1], fp = tab[2], fn = tab[3], vn = tab[4],
    indicador = c("sens", "sens_lb", "sens_ub",
                  "spec", "spec_lb", "spec_ub",
                  "ppv", "ppv_lb", "ppv_ub",
                  "npv", "npv_lb", "npv_ub",
                  "lr_pos", "lr_neg",
                  "or", "or_lb", "or_ub",
                  "youden"),
    epi2x2 = c(m("sensibilidad", "estimador"), m("sensibilidad", "ic_inf"), m("sensibilidad", "ic_sup"),
               m("especificidad", "estimador"), m("especificidad", "ic_inf"), m("especificidad", "ic_sup"),
               m("vpp", "estimador"), m("vpp", "ic_inf"), m("vpp", "ic_sup"),
               m("vpn", "estimador"), m("vpn", "ic_inf"), m("vpn", "ic_sup"),
               m("lr_pos", "estimador"), m("lr_neg", "estimador"),
               m("or", "estimador"), m("or", "ic_inf"), m("or", "ic_sup"),
               m("youden", "estimador")),
    epiR   = c(g("se", "est"), g("se", "lower"), g("se", "upper"),
               g("sp", "est"), g("sp", "lower"), g("sp", "upper"),
               g("pv.pos", "est"), g("pv.pos", "lower"), g("pv.pos", "upper"),
               g("pv.neg", "est"), g("pv.neg", "lower"), g("pv.neg", "upper"),
               g("lr.pos", "est"), g("lr.neg", "est"),
               g("diag.or", "est"), g("diag.or", "lower"), g("diag.or", "upper"),
               g("youden", "est")),
    stringsAsFactors = FALSE)
}

detalle <- do.call(rbind, lapply(seq_along(tablas), comparar))
detalle$dif_abs <- abs(detalle$epi2x2 - detalle$epiR)
detalle$coincide_4dec <- round(detalle$epi2x2, 4) == round(detalle$epiR, 4)

resumen <- data.frame(
  tabla = seq_along(tablas),
  n_comparados = as.vector(tapply(detalle$coincide_4dec, detalle$tabla, length)),
  n_coinciden = as.vector(tapply(detalle$coincide_4dec, detalle$tabla, sum)),
  max_dif_abs = as.vector(tapply(detalle$dif_abs, detalle$tabla, max))
)

cat("\n=== Resumen por tabla (epi2x2 vs epiR) ===\n")
print(resumen, row.names = FALSE)

cat("\n=== Indicadores que NO coinciden a 4 decimales ===\n")
fallos <- detalle[!detalle$coincide_4dec, ]
if (nrow(fallos) == 0) cat("Ninguno\n") else print(fallos, row.names = FALSE)

write.csv(detalle, "validacion_externa_epiR.csv", row.names = FALSE)
cat("\nDetalle completo guardado en validacion_externa_epiR.csv\n")
