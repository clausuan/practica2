*  ==========================================================================
* comprobacion.do - Validacion de epi2x2 en Stata (19 escenarios)
* Grupo: 2
* Integrantes (apellidos, nombre - usuario de GitHub):
*   - Suano Gil, Claudia - clausuan
*   - Robledillo Manotas, Daniel - danierobleman
*   - García de Paz, Paula Cristina - paulacga
*   - Valero de Bartolomé, Claudia - claudv02
*   - Carmona García, Pablo - pcarmo04
*   - Sánchez Escobar, Sara - sasanc17
* Uso: ejecutar el script completo para correr los escenarios de validacion.
* ==========================================================================


version 14.0
clear all
set more off
capture log close
log using "comprobacion_stata.log", replace text

capture ado uninstall epi2x2
net install epi2x2, from("https://raw.githubusercontent.com/clausuan/practica2/main/stata/") replace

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
    local estado "ok"
    if `rc' != 0 local estado "error"
    file write fh "`id',`desc',`vp',`fp',`fn',`vn',`estado',`rc'"
    foreach s in sens sens_lb sens_ub spec spec_lb spec_ub ppv ppv_lb ppv_ub npv npv_lb npv_ub lr_pos lr_neg or or_lb or_ub youden {
        if `rc' == 0 {
            file write fh "," %18.12g (r(`s'))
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
display _n as text "Resultados completos guardados en resultados_Stata.csv"
log close
