{smcl}
{* *! version 0.1.0  09dec2026}{...}
{title:Titulo}

{phang}{bf:epi2x2} {hline 2} Indicadores de rendimiento diagnostico desde una tabla 2x2

{title:Sintaxis}

{p 8 16 2}{cmd:epi2x2} {it:vp fp fn vn} [{cmd:,} {opt l:evel(#)}]

{title:Argumentos}

{synoptset 12}{...}
{synopt:{it:vp}}verdaderos positivos (entero >= 0){p_end}
{synopt:{it:fp}}falsos positivos (entero >= 0){p_end}
{synopt:{it:fn}}falsos negativos (entero >= 0){p_end}
{synopt:{it:vn}}verdaderos negativos (entero >= 0){p_end}

{title:Opciones}

{phang}{opt level(#)} nivel de confianza en porcentaje; por defecto 95.{p_end}

{title:Descripcion}

{pstd}Calcula sensibilidad, especificidad, VPP y VPN con IC de Wilson,
LR+ y LR- (sin IC), odds ratio diagnostico con IC de Woolf e indice de Youden.
Los indicadores no definidos se devuelven como missing ({cmd:.}) con un aviso;
no se aplica ninguna correccion de continuidad.{p_end}

{title:Ejemplo}

{phang2}{cmd:. epi2x2 11 34 2 294}{p_end}
{phang2}{cmd:. return list}{p_end}

{title:Resultados almacenados}

{pstd}{cmd:epi2x2} guarda en {cmd:r()}:{p_end}

{synoptset 14 tabbed}{...}
{synopt:{cmd:r(vp)}, {cmd:r(fp)}, {cmd:r(fn)}, {cmd:r(vn)}}recuentos de entrada{p_end}
{synopt:{cmd:r(level)}}nivel de confianza{p_end}
{synopt:{cmd:r(sens)}, {cmd:r(sens_lb)}, {cmd:r(sens_ub)}}sensibilidad e IC{p_end}
{synopt:{cmd:r(spec)}, {cmd:r(spec_lb)}, {cmd:r(spec_ub)}}especificidad e IC{p_end}
{synopt:{cmd:r(ppv)}, {cmd:r(ppv_lb)}, {cmd:r(ppv_ub)}}VPP e IC{p_end}
{synopt:{cmd:r(npv)}, {cmd:r(npv_lb)}, {cmd:r(npv_ub)}}VPN e IC{p_end}
{synopt:{cmd:r(lr_pos)}, {cmd:r(lr_neg)}}razones de verosimilitud{p_end}
{synopt:{cmd:r(or)}, {cmd:r(or_lb)}, {cmd:r(or_ub)}}odds ratio diagnostico e IC{p_end}
{synopt:{cmd:r(youden)}}indice de Youden{p_end}
