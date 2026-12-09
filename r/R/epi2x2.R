#' Indicadores diagnosticos a partir de una tabla 2x2
#'
#' @param vp Verdaderos positivos (entero >= 0).
#' @param fp Falsos positivos (entero >= 0).
#' @param fn Falsos negativos (entero >= 0).
#' @param vn Verdaderos negativos (entero >= 0).
#' @param conf_level Nivel de confianza (por defecto 0.95).
#'
#' @return Objeto con los indicadores y sus IC al 95 %.
#' @export
#' @examples
#' epi2x2(vp = 11, fp = 34, fn = 2, vn = 294)
epi2x2 <- function(vp, fp, fn, vn, conf_level = 0.95) {

  # 1. VALIDACION DE ARGUMENTOS  (TODO)

  # 2. CALCULO DE INDICADORES    (TODO)
  #    sensibilidad, especificidad (+IC)
  #    VPP, VPN (+IC)
  #    LR+, LR-
  #    OR diagnostico (+IC)
  #    Youden

  # 3. DEVOLVER RESULTADO        (TODO)
  stop("Funcion aun no implementada")
}
