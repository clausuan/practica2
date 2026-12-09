#' Indicadores diagnosticos desde una tabla 2x2
#'
#' Sensibilidad, especificidad, VPP y VPN (IC de Wilson), LR+ y LR-,
#' odds ratio diagnostico (IC de Woolf) e indice de Youden.
#' Los indicadores no definidos (ceros) se devuelven como NA con un aviso.
#'
#' @param vp,fp,fn,vn Recuentos de la tabla: enteros mayores o iguales que 0.
#' @param conf_level Nivel de confianza (por defecto 0.95).
#'
#' @return Un data.frame con el estimador y los limites del IC de cada indicador.
#' @export
#' @examples
#' epi2x2(vp = 11, fp = 34, fn = 2, vn = 294)
epi2x2 <- function(vp, fp, fn, vn, conf_level = 0.95) {
  
  # 1. Validacion de argumentos
  recuentos <- list(vp = vp, fp = fp, fn = fn, vn = vn)
  for (nombre in names(recuentos)) {
    v <- recuentos[[nombre]]
    if (!is.numeric(v) || length(v) != 1 || is.na(v) || !is.finite(v) ||
        v < 0 || v != round(v)) {
      stop("`", nombre, "` debe ser un unico entero >= 0 (sin NA ni texto).",
           call. = FALSE)
    }
  }
  if (!is.numeric(conf_level) || length(conf_level) != 1 ||
      is.na(conf_level) || conf_level <= 0 || conf_level >= 1) {
    stop("`conf_level` debe ser un numero entre 0 y 1.", call. = FALSE)
  }
  if (vp + fp + fn + vn == 0) {
    stop("La tabla esta vacia: algun recuento debe ser mayor que 0.",
         call. = FALSE)
  }
  
  # 2. Proporciones con IC de Wilson: devuelve c(estimador, inf, sup)
  z <- stats::qnorm(1 - (1 - conf_level) / 2)
  wilson <- function(x, n) {
    if (n == 0) return(c(NA_real_, NA_real_, NA_real_))
    centro <- (x + z^2 / 2) / (n + z^2)
    mitad  <- z / (n + z^2) * sqrt(x * (n - x) / n + z^2 / 4)
    c(x / n, max(0, centro - mitad), min(1, centro + mitad))
  }
  sens <- wilson(vp, vp + fn)
  espe <- wilson(vn, vn + fp)
  vpp  <- wilson(vp, vp + fp)
  vpn  <- wilson(vn, vn + fn)
  
  # 3. Razones de verosimilitud (sin IC)
  lr_pos <- if (fp == 0 || is.na(sens[1])) NA_real_ else sens[1] / (1 - espe[1])
  lr_neg <- if (vn == 0 || is.na(sens[1])) NA_real_ else (1 - sens[1]) / espe[1]
  
  # 4. Odds ratio diagnostico con IC de Woolf (sin correccion)
  or <- c(NA_real_, NA_real_, NA_real_)
  if (min(vp, fp, fn, vn) > 0) {
    est <- (vp * vn) / (fp * fn)
    se  <- sqrt(1 / vp + 1 / fp + 1 / fn + 1 / vn)
    or  <- c(est, exp(log(est) + c(-1, 1) * z * se))
  }
  
  # 5. Indice de Youden
  youden <- sens[1] + espe[1] - 1
  
  # 6. Resultado
  res <- data.frame(
    indicador = c("sensibilidad", "especificidad", "vpp", "vpn",
                  "lr_pos", "lr_neg", "or", "youden"),
    estimador = c(sens[1], espe[1], vpp[1], vpn[1], lr_pos, lr_neg, or[1], youden),
    ic_inf    = c(sens[2], espe[2], vpp[2], vpn[2], NA, NA, or[2], NA),
    ic_sup    = c(sens[3], espe[3], vpp[3], vpn[3], NA, NA, or[3], NA)
  )
  if (anyNA(res$estimador)) {
    warning("Algun indicador no esta definido (NA) por celdas con valor 0.",
            call. = FALSE)
  }
  res
}
