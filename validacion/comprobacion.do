* ==========================================================================
* comprobacion.do - Validacion de epi2x2 en Stata
* Grupo: 2
* Integrantes (apellidos, nombre - usuario de GitHub):
*   - Suano Gil, Claudia - clausuan
*   - Robledillo Manotas, Daniel - danierobleman
*   - García de Paz, Paula Cristina - PaulaCristinaGDP
*   - Valero de Bartolomé, Claudia - claudv02
*   - Carmona García, Pablo - pcarmo04
*   - Sánchez Escobar, Sara - sasanc17
*
* Uso (paso 1 de 2):
*   1. Fijar como directorio de trabajo una carpeta que NO contenga
*      epi2x2.ado (File > Change working directory) y ejecutar este
*      do-file completo. Asi se usa la version instalada desde GitHub.
*   2. Despues, ejecutar comprobacion.R EN LA MISMA CARPETA: lee los
*      resultados de Stata, compara R vs Stata y contrasta con epiR.
*
* Bloques:
*   Bloque 0. Instalacion limpia de epi2x2 desde GitHub.
*   Bloque 1. 19 escenarios de prueba -> resultados_Stata.csv
*   Bloque 2. Contraste con comandos nativos de Stata (cii, cci)
*             -> contraste_Stata_nativo.csv
* ==========================================================================

version 14.0
clear all
set more off
capture log close
log using "comprobacion_stata.log", replace text

* --------------------------------------------------------------------------
* Bloque 0. Instalacion desde GitHub (se desinstala antes cualquier version)
* --------------------------------------------------------------------------
* Si la carpeta contiene una copia local de epi2x2.ado, Stata la usaria en
* lugar de la instalada desde GitHub: se detiene la ejecucion.
capture confirm file "epi2x2.ado"
if _rc == 0 {
    display as error "Esta carpeta contiene epi2x2.ado: ejecuta el do-file en otra carpeta"
    log close
    exit 602
}
capture ado uninstall epi2x2
net install epi2x2, from("https://raw.githubusercontent.com/clausuan/practica2/main/stata/") replace
which epi2x2

* --------------------------------------------------------------------------
* Bloque 1. Escenarios de prueba (los mismos que en comprobacion.R)
* --------------------------------------------------------------------------
capture program drop _epi2x2_chk
program define _epi2x2_chk
    args id desc vp fp fn vn opc
    display _n as text "--- Escenario `id' (`desc'): `vp' `fp' `fn' `vn' `opc'"
    if `"`opc'"' != "" {
        capture noisily epi2x2 `vp' `fp' `fn' `vn', `opc'
    }
    else {
        capture noisily epi2x2 `vp' `fp' `fn' `vn'
    }
    local rc = _rc

    * Mismo criterio que en R: "aviso" si algun estimador puntual no esta definido
    local estado "ok"
    if `rc' != 0 {
        local estado "error"
    }
    else {
        foreach s in sens spec ppv npv lr_pos lr_neg or youden {
            if missing(r(`s')) local estado "aviso"
        }
    }

    file write fh "`id',`desc',`vp',`fp',`fn',`vn',`estado',`rc'"
    foreach s in sens sens_lb sens_ub spec spec_lb spec_ub ppv ppv_lb ppv_ub npv npv_lb npv_ub lr_pos lr_neg or or_lb or_ub youden {
        if `rc' == 0 {
            * 17 cifras significativas: precision completa de doble precision
            file write fh "," %24.17g (r(`s'))
        }
        else {
            file write fh ","
        }
    }
    file write fh _n
end

file open fh using "resultados_Stata.csv", write replace
file write fh "id,descripcion,vp,fp,fn,vn,estado,rc,sens,sens_lb,sens_ub,spec,spec_lb,spec_ub,ppv,ppv_lb,ppv_ub,npv,npv_lb,npv_ub,lr_pos,lr_neg,or,or_lb,or_ub,youden" _n

_epi2x2_chk 1  caso_clinico_comun 11 34 2 294
_epi2x2_chk 2  vp_cero 0 5 3 10
_epi2x2_chk 3  fp_cero 5 0 3 10
_epi2x2_chk 4  fn_cero 5 3 0 10
_epi2x2_chk 5  vn_cero 5 3 2 0
_epi2x2_chk 6  tabla_vacia 0 0 0 0
_epi2x2_chk 7  negativo -1 3 2 10
_epi2x2_chk 8  no_entero 1.5 3 2 10
_epi2x2_chk 9  perdido . 3 2 10
_epi2x2_chk 10 texto abc 3 2 10
_epi2x2_chk 11 balanceada 10 10 10 10
_epi2x2_chk 12 recuentos_grandes 1000000 2000000 3000000 4000000
_epi2x2_chk 13 sens_no_definida 0 5 0 10
_epi2x2_chk 14 spec_no_definida 5 0 3 0
_epi2x2_chk 15 vpp_no_definido 0 0 3 10
_epi2x2_chk 16 vpn_no_definido 5 3 0 0
_epi2x2_chk 17 nivel_90 11 34 2 294 level(90)
_epi2x2_chk 18 nivel_invalido 11 34 2 294 level(150)
* En Stata se pasan solo 3 recuentos; en R, un vector en vp
_epi2x2_chk 19 argumento_mal_formado 11 34 2

file close fh

* --------------------------------------------------------------------------
* Bloque 2. Contraste con comandos nativos de Stata
*   - Proporciones: cii proportions n x, wilson. Esta sintaxis existe desde
*     Stata 14.1, por eso se ejecuta con el prefijo "version 14.1:" (el resto
*     del do-file esta en version 14.0). Devuelve r(proportion), r(lb), r(ub).
*   - OR: cci con casos = D+ y expuestos = T+, es decir, cci VP FN FP VN, woolf
* --------------------------------------------------------------------------
capture program drop _cmp
program define _cmp
    args t ind mio ref
    local ok = (round(`mio', 0.0001) == round(`ref', 0.0001))
    file write fc "`t',`ind'," %24.17g (`mio') "," %24.17g (`ref') ",`ok'" _n
    display as text "Tabla `t'  " %-8s "`ind'" "  epi2x2 = " as result %10.4f `mio' ///
        as text "   Stata = " as result %10.4f `ref' as text cond(`ok', "   OK", "   REVISAR")
end

file open fc using "contraste_Stata_nativo.csv", write replace
file write fc "tabla,indicador,epi2x2,stata_nativo,coincide_4dec" _n

local t = 0
foreach tab in "11 34 2 294" "10 10 10 10" "30 10 5 100" "3 2 1 50" "5 40 15 300" {
    local ++t
    tokenize `tab'
    local a `1'
    local b `2'
    local c `3'
    local d `4'
    display _n as text "=== Tabla `t': VP=`a' FP=`b' FN=`c' VN=`d' ==="

    quietly epi2x2 `a' `b' `c' `d'
    foreach s in sens sens_lb sens_ub spec spec_lb spec_ub ppv ppv_lb ppv_ub npv npv_lb npv_ub or or_lb or_ub {
        scalar e_`s' = r(`s')
    }

    version 14.1: quietly cii proportions `=`a'+`c'' `a', wilson
    _cmp `t' sens    e_sens    r(proportion)
    _cmp `t' sens_lb e_sens_lb r(lb)
    _cmp `t' sens_ub e_sens_ub r(ub)

    version 14.1: quietly cii proportions `=`d'+`b'' `d', wilson
    _cmp `t' spec    e_spec    r(proportion)
    _cmp `t' spec_lb e_spec_lb r(lb)
    _cmp `t' spec_ub e_spec_ub r(ub)

    version 14.1: quietly cii proportions `=`a'+`b'' `a', wilson
    _cmp `t' ppv     e_ppv     r(proportion)
    _cmp `t' ppv_lb  e_ppv_lb  r(lb)
    _cmp `t' ppv_ub  e_ppv_ub  r(ub)

    version 14.1: quietly cii proportions `=`d'+`c'' `d', wilson
    _cmp `t' npv     e_npv     r(proportion)
    _cmp `t' npv_lb  e_npv_lb  r(lb)
    _cmp `t' npv_ub  e_npv_ub  r(ub)

    quietly cci `a' `c' `b' `d', woolf
    _cmp `t' or      e_or      r(or)
    _cmp `t' or_lb   e_or_lb   r(lb_or)
    _cmp `t' or_ub   e_or_ub   r(ub_or)
}
file close fc

display _n as text "Guardados: resultados_Stata.csv, contraste_Stata_nativo.csv y comprobacion_stata.log"
display as text "Siguiente paso: ejecutar comprobacion.R en esta misma carpeta."
log close
