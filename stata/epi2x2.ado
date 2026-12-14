*! version 0.1.1  14dec2026
*! Indicadores de rendimiento diagnostico desde una tabla 2x2
program define epi2x2, rclass
    version 14.0
    syntax anything(name=entradas id="VP FP FN VN") [, Level(real 95)]

    * ---- 1. Validacion de argumentos ------------------------------------
    local nargs : word count `entradas'
    if `nargs' != 4 {
        display as error "epi2x2: se requieren exactamente 4 recuentos (vp fp fn vn)"
        exit 198
    }
    if missing(`level') | `level' <= 0 | `level' >= 100 {
        display as error "epi2x2: level() debe estar estrictamente entre 0 y 100"
        exit 198
    }

    local nombres vp fp fn vn
    forvalues i = 1/4 {
        local nom : word `i' of `nombres'
        local tok : word `i' of `entradas'
        if regexm(`"`tok'"', "^\.[a-z]?$") {
            display as error "epi2x2: `nom' no puede ser un valor perdido"
            exit 198
        }
        capture confirm number `tok'
        if _rc {
            display as error "epi2x2: `nom' debe ser un numero (se recibio: `tok')"
            exit 198
        }
        local val = real("`tok'")
        if missing(`val') {
            display as error "epi2x2: `nom' no puede ser un valor perdido ni infinito"
            exit 198
        }
        if `val' < 0 {
            display as error "epi2x2: `nom' no puede ser negativo"
            exit 198
        }
        if `val' != floor(`val') {
            display as error "epi2x2: `nom' debe ser un numero entero"
            exit 198
        }
        local `nom' = `val'
    }
    if `vp' + `fp' + `fn' + `vn' == 0 {
        display as error "epi2x2: la tabla esta vacia (al menos un recuento debe ser > 0)"
        exit 198
    }

    * ---- 2. Proporciones con IC de Wilson -------------------------------
    tempname z
    scalar `z' = invnormal(1 - (1 - `level'/100)/2)

    tempname sens sens_lb sens_ub spec spec_lb spec_ub
    tempname ppv ppv_lb ppv_ub npv npv_lb npv_ub

    if (`vp' + `fn') == 0 display as text "Aviso: sensibilidad no definida (VP + FN = 0)."
    _epi2x2_wilson `vp' `=`vp' + `fn'' `z'
    scalar `sens' = r(est)
    scalar `sens_lb' = r(lb)
    scalar `sens_ub' = r(ub)

    if (`vn' + `fp') == 0 display as text "Aviso: especificidad no definida (VN + FP = 0)."
    _epi2x2_wilson `vn' `=`vn' + `fp'' `z'
    scalar `spec' = r(est)
    scalar `spec_lb' = r(lb)
    scalar `spec_ub' = r(ub)

    if (`vp' + `fp') == 0 display as text "Aviso: VPP no definido (VP + FP = 0)."
    _epi2x2_wilson `vp' `=`vp' + `fp'' `z'
    scalar `ppv' = r(est)
    scalar `ppv_lb' = r(lb)
    scalar `ppv_ub' = r(ub)

    if (`vn' + `fn') == 0 display as text "Aviso: VPN no definido (VN + FN = 0)."
    _epi2x2_wilson `vn' `=`vn' + `fn'' `z'
    scalar `npv' = r(est)
    scalar `npv_lb' = r(lb)
    scalar `npv_ub' = r(ub)

    * ---- 3. Razones de verosimilitud (sin IC) ---------------------------
    tempname lrp lrn na
    scalar `na' = .
    scalar `lrp' = .
    scalar `lrn' = .
    if missing(`sens') | missing(`spec') {
        display as text "Aviso: LR+ y LR- no definidas (sensibilidad o especificidad no definida)."
    }
    else {
        if `fp' == 0 {
            display as text "Aviso: LR+ no definida (FP = 0: denominador cero)."
        }
        else {
            scalar `lrp' = `sens' / (1 - `spec')
        }
        if `vn' == 0 {
            display as text "Aviso: LR- no definida (VN = 0: especificidad cero)."
        }
        else {
            scalar `lrn' = (1 - `sens') / `spec'
        }
    }

    * ---- 4. Odds ratio diagnostico con IC de Woolf ----------------------
    tempname orr or_lb or_ub selog
    scalar `orr' = .
    scalar `or_lb' = .
    scalar `or_ub' = .
    if `vp' == 0 | `fp' == 0 | `fn' == 0 | `vn' == 0 {
        display as text "Aviso: OR no definido (alguna celda es 0); no se aplica correccion."
    }
    else {
        scalar `orr' = (`vp' * `vn') / (`fp' * `fn')
        scalar `selog' = sqrt(1/`vp' + 1/`fp' + 1/`fn' + 1/`vn')
        scalar `or_lb' = exp(ln(`orr') - `z' * `selog')
        scalar `or_ub' = exp(ln(`orr') + `z' * `selog')
    }

    * ---- 5. Indice de Youden --------------------------------------------
    tempname youden
    scalar `youden' = .
    if !missing(`sens') & !missing(`spec') {
        scalar `youden' = `sens' + `spec' - 1
    }
    else {
        display as text "Aviso: indice de Youden no definido."
    }

    * ---- 6. Salida por pantalla -----------------------------------------
    display as text _n "Tabla 2x2 (filas: prueba; columnas: condicion real)"
    display as text _col(10) %10s "D+" %10s "D-"
    display as text "  T+" as result _col(10) %10.0f `vp' %10.0f `fp'
    display as text "  T-" as result _col(10) %10.0f `fn' %10.0f `vn'
    display as text _n "Indicadores (IC de Wilson al `level'% para proporciones)"
    display as text "{hline 62}"
    display as text %-16s "Indicador" _col(20) %10s "Estimador" _col(34) %10s "IC inf" _col(46) %10s "IC sup"
    display as text "{hline 62}"
    _epi2x2_fila "Sensibilidad"  `sens'  `sens_lb' `sens_ub'
    _epi2x2_fila "Especificidad" `spec'  `spec_lb' `spec_ub'
    _epi2x2_fila "VPP"           `ppv'   `ppv_lb'  `ppv_ub'
    _epi2x2_fila "VPN"           `npv'   `npv_lb'  `npv_ub'
    _epi2x2_fila "LR+"           `lrp'   `na'      `na'
    _epi2x2_fila "LR-"           `lrn'   `na'      `na'
    _epi2x2_fila "OR (Woolf)"    `orr'   `or_lb'   `or_ub'
    _epi2x2_fila "Youden (J)"    `youden' `na'     `na'
    display as text "{hline 62}"

    * ---- 7. Resultados en r() -------------------------------------------
    return scalar vp = `vp'
    return scalar fp = `fp'
    return scalar fn = `fn'
    return scalar vn = `vn'
    return scalar level = `level'
    return scalar sens = `sens'
    return scalar sens_lb = `sens_lb'
    return scalar sens_ub = `sens_ub'
    return scalar spec = `spec'
    return scalar spec_lb = `spec_lb'
    return scalar spec_ub = `spec_ub'
    return scalar ppv = `ppv'
    return scalar ppv_lb = `ppv_lb'
    return scalar ppv_ub = `ppv_ub'
    return scalar npv = `npv'
    return scalar npv_lb = `npv_lb'
    return scalar npv_ub = `npv_ub'
    return scalar lr_pos = `lrp'
    return scalar lr_neg = `lrn'
    return scalar or = `orr'
    return scalar or_lb = `or_lb'
    return scalar or_ub = `or_ub'
    return scalar youden = `youden'
end

* IC de Wilson (score, sin correccion de continuidad).
* Equivale a prop.test(x, n, correct = FALSE) en R y a
* `cii proportions n x, wilson` en Stata.
program define _epi2x2_wilson, rclass
    args x n z
    if `n' == 0 {
        return scalar est = .
        return scalar lb = .
        return scalar ub = .
        exit
    }
    tempname centro mitad
    scalar `centro' = (`x' + `z'^2 / 2) / (`n' + `z'^2)
    scalar `mitad'  = `z' / (`n' + `z'^2) * sqrt(`x' * (`n' - `x') / `n' + `z'^2 / 4)
    return scalar est = `x' / `n'
    return scalar lb = max(0, `centro' - `mitad')
    return scalar ub = min(1, `centro' + `mitad')
end

* Imprime una fila de la tabla de resultados.
program define _epi2x2_fila
    args nombre est lb ub
    display as text %-16s "`nombre'" as result _col(20) %10.4f scalar(`est') ///
        _col(34) %10.4f scalar(`lb') _col(46) %10.4f scalar(`ub')
end
