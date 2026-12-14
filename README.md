# Herramienta Epidemiológica Dual (R + Stata)

**Práctica II — Software para la Gestión de Bases de Datos (Temas 9 y 10)**
**Repositorio:** <https://github.com/clausuan/practica2>

## 1. Descripción y objetivo

`epi2x2` calcula los indicadores de rendimiento diagnóstico y de asociación a partir de una tabla de contingencia 2 × 2. La misma herramienta está implementada dos veces, con los mismos métodos estadísticos:

- un **paquete de R** (`epi2x2`), instalable desde GitHub;
- un **comando de Stata** (`epi2x2`), instalable con `net install`.

Ambas implementaciones reciben los cuatro recuentos de la tabla y devuelven los mismos indicadores. Sus resultados coinciden hasta el cuarto decimal y se han contrastado con una referencia externa (`epiR`) y con los comandos nativos de Stata (`cii` y `cci`).

La tabla de entrada es:

| | Enfermo / evento (D+) | Sano / no evento (D−) |
|---|:---:|:---:|
| **Prueba positiva (T+)** | VP | FP |
| **Prueba negativa (T−)** | FN | VN |

## 2. Organización del repositorio

```text
practica2/
├── R/epi2x2.R              # Función principal de R
├── man/epi2x2.Rd           # Ayuda de la función (se genera con roxygen2)
├── DESCRIPTION             # Metadatos del paquete de R
├── NAMESPACE               # Funciones exportadas (generado)
├── stata/
│   ├── epi2x2.ado          # Comando de Stata
│   ├── epi2x2.sthlp        # Ayuda del comando (help epi2x2)
│   ├── epi2x2.pkg          # Lista de archivos para net install
│   └── stata.toc           # Índice de instalación de Stata
├── validacion/             # Scripts y resultados de las pruebas (ver apartado 8)
├── LICENSE, LICENSE.md     # Licencia MIT
├── .Rbuildignore
├── .gitignore
└── README.md
```

## 3. Instalación y carga

### R

Desde una sesión de R con conexión a Internet:

```r
install.packages("remotes")
remotes::install_github("clausuan/practica2")
library(epi2x2)
```

### Stata

Desde una sesión de Stata (versión 14 o superior) con conexión a Internet:

```stata
net install epi2x2, from("https://raw.githubusercontent.com/clausuan/practica2/main/stata/") replace
help epi2x2
```

Si ya había una versión instalada, se puede quitar antes con `ado uninstall epi2x2`.

## 4. Argumentos y resultados

### Argumentos de entrada

| Argumento | Significado | Posición en la tabla |
|---|---|---|
| `vp` / `VP` | Verdaderos positivos | Prueba positiva, enfermo |
| `fp` / `FP` | Falsos positivos | Prueba positiva, sano |
| `fn` / `FN` | Falsos negativos | Prueba negativa, enfermo |
| `vn` / `VN` | Verdaderos negativos | Prueba negativa, sano |

El orden es siempre **VP, FP, FN, VN**. Los cuatro deben ser números enteros mayores o iguales que 0.

- En R también existe `conf_level` (por defecto `0.95`), un número entre 0 y 1.
- En Stata, la opción `level(#)` (por defecto `95`) toma un valor entre 0 y 100.

### Resultados en R

`epi2x2()` devuelve un `data.frame` con una fila por indicador y las columnas:

| Columna | Contenido |
|---|---|
| `indicador` | `sensibilidad`, `especificidad`, `vpp`, `vpn`, `lr_pos`, `lr_neg`, `or`, `youden` |
| `estimador` | Estimación puntual |
| `ic_inf`, `ic_sup` | Límites del IC al 95 %. Son `NA` en `lr_pos`, `lr_neg` y `youden`, porque no se solicita su IC |

### Resultados en Stata

El comando muestra una tabla en pantalla y guarda en `r()` los siguientes escalares, que pueden recuperarse con `return list`:

| Resultado | Contenido |
|---|---|
| `r(vp)`, `r(fp)`, `r(fn)`, `r(vn)`, `r(level)` | Datos de entrada y nivel de confianza |
| `r(sens)`, `r(sens_lb)`, `r(sens_ub)` | Sensibilidad e IC |
| `r(spec)`, `r(spec_lb)`, `r(spec_ub)` | Especificidad e IC |
| `r(ppv)`, `r(ppv_lb)`, `r(ppv_ub)` | VPP e IC |
| `r(npv)`, `r(npv_lb)`, `r(npv_ub)` | VPN e IC |
| `r(lr_pos)`, `r(lr_neg)` | LR+ y LR− |
| `r(or)`, `r(or_lb)`, `r(or_ub)` | Odds ratio diagnóstico e IC |
| `r(youden)` | Índice de Youden |

Los indicadores no definidos se devuelven como `NA` en R y como valor perdido (`.`) en Stata.

## 5. Ejemplos de uso

Caso clínico del enunciado: `VP = 11`, `FP = 34`, `FN = 2`, `VN = 294`.

### R

```r
library(epi2x2)
resultado <- epi2x2(vp = 11, fp = 34, fn = 2, vn = 294)
print(resultado, digits = 7)
```

```text
      indicador  estimador     ic_inf      ic_sup
1  sensibilidad  0.8461538  0.5776537   0.9567418
2 especificidad  0.8963415  0.8586379   0.9248688
3           vpp  0.2444444  0.1423548   0.3867338
4           vpn  0.9932432  0.9757029   0.9981451
5        lr_pos  8.1628959         NA          NA
6        lr_neg  0.1716379         NA          NA
7            or 47.5588235 10.1154554 223.6025571
8        youden  0.7424953         NA          NA
```

### Stata

```stata
epi2x2 11 34 2 294
return list
display r(sens)
```

```text
Indicadores (IC de Wilson al 95% para proporciones)
--------------------------------------------------------------
Indicador           Estimador        IC inf      IC sup
--------------------------------------------------------------
Sensibilidad           0.8462        0.5777      0.9567
Especificidad          0.8963        0.8586      0.9249
VPP                    0.2444        0.1424      0.3867
VPN                    0.9932        0.9757      0.9981
LR+                    8.1629             .           .
LR-                    0.1716             .           .
OR (Woolf)            47.5588       10.1155    223.6026
Youden (J)             0.7425             .           .
--------------------------------------------------------------
```

## 6. Indicadores y métodos estadísticos

| Indicador | Fórmula | IC implementado |
|---|---|---|
| Sensibilidad (Se) | VP / (VP + FN) | Wilson (score) |
| Especificidad (Sp) | VN / (VN + FP) | Wilson (score) |
| Valor predictivo positivo (VPP) | VP / (VP + FP) | Wilson (score) |
| Valor predictivo negativo (VPN) | VN / (VN + FN) | Wilson (score) |
| Razón de verosimilitud positiva (LR+) | Se / (1 − Sp) | No solicitado |
| Razón de verosimilitud negativa (LR−) | (1 − Se) / Sp | No solicitado |
| Odds ratio diagnóstico (OR) | (VP · VN) / (FP · FN) | Woolf (escala logarítmica) |
| Índice de Youden (J) | Se + Sp − 1 | No solicitado |

**Intervalo de Wilson.** Para una proporción `x/n` y el cuantil normal `z` del nivel elegido (1,96 al 95 %):

```text
centro  = (x + z²/2) / (n + z²)
mitad   = z / (n + z²) · sqrt( x(n − x)/n + z²/4 )
IC      = [ max(0, centro − mitad), min(1, centro + mitad) ]
```

Es el intervalo que devuelve `prop.test(x, n, correct = FALSE)` en R.

**Intervalo del OR (Woolf).** Con las cuatro celdas positivas:

```text
SE(log OR) = sqrt( 1/VP + 1/FP + 1/FN + 1/VN )
IC         = exp( log(OR) ± z · SE(log OR) )
```

### Justificación metodológica

- **Wilson frente a Wald.** El intervalo de Wald funciona mal con tamaños pequeños o proporciones cercanas a 0 o 1, algo habitual en estas tablas (por ejemplo, 11 de 13 enfermos detectados, o un VPN de 0,99). Wilson tiene mejor cobertura y no produce límites fuera de [0, 1] (Brown, Cai y DasGupta, 2001).
- **Wilson frente al exacto de Clopper-Pearson.** Se eligió Wilson porque su cobertura media se acerca más al nivel nominal y los intervalos son menos conservadores. Se calcula con una fórmula cerrada, sencilla de replicar con exactitud en R y en Stata.
- **OR con Woolf.** Es el método estándar para el IC del odds ratio, apoyado en la normalidad asintótica de log(OR). Si alguna celda es cero, no es estimable.
- **LR y Youden sin IC.** El enunciado solo solicita su estimación puntual.
- **Mismos métodos en ambos lenguajes.** R y Stata usan fórmulas idénticas y no redondean los valores intermedios, lo que permite la concordancia hasta el cuarto decimal.

## 7. Validación de argumentos y casos límite

**Entradas no válidas (error en ambos lenguajes).**

- Valores que no son numéricos (texto), ausentes (`NA`, `.`), infinitos o negativos.
- Valores no enteros (por ejemplo, `1.5`).
- En R, argumentos con longitud distinta de 1. En Stata, un número de argumentos distinto de 4.
- Tabla vacía (los cuatro recuentos iguales a 0).
- Nivel de confianza fuera de rango.

**Resultados no definidos (se devuelven como `NA` en R y `.` en Stata, con un aviso).**

| Situación | Efecto |
|---|---|
| `VP + FN = 0` | Sensibilidad y su IC no definidos (y, por tanto, LR+, LR− y Youden) |
| `VN + FP = 0` | Especificidad y su IC no definidos (y, por tanto, LR+, LR− y Youden) |
| `VP + FP = 0` | VPP y su IC no definidos |
| `VN + FN = 0` | VPN y su IC no definidos |
| `FP = 0` | LR+ no definida (división por cero) |
| `VN = 0` | LR− no definida (especificidad igual a cero) |
| Alguna celda igual a 0 | OR y su IC no definidos |

**Criterios.**

- No se aplica ninguna corrección de continuidad (como Haldane-Anscombe), para no alterar las estimaciones. Cuando una medida no está definida, se informa en lugar de modificar los datos.
- Se devuelve un valor perdido en lugar de `Inf`, para que la salida sea finita y común a R y Stata. En algunas tablas, el valor matemático ampliado de una LR sería infinito.
- Si alguna celda es 0, el OR se devuelve completo como no definido. Cuando VP = 0 o VN = 0 la estimación puntual valdría 0, pero el intervalo de Woolf exige log(OR) y no puede calcularse; se prefiere no dar una estimación sin intervalo. `epiR` devuelve en ese caso OR = 0 con límite superior no definido (ver apartado 8).
- R emite un aviso general (`Algún indicador no está definido`). Stata indica además cuál es el indicador afectado. El comportamiento es el mismo.

## 8. Pruebas y validación

La carpeta `validacion/` contiene los scripts y los resultados de las pruebas:

| Archivo | Contenido |
|---|---|
| `comprobacion.do` | **Paso 1.** Instala el comando desde GitHub, ejecuta los 19 escenarios y contrasta con `cii` y `cci` de Stata |
| `comprobacion.R` | **Paso 2 (script maestro).** Instala el paquete desde GitHub, ejecuta los 19 escenarios, compara R con Stata y contrasta con `epiR` |
| `resultados_Stata.csv`, `comprobacion_stata.log` | Resultados y registro de la ejecución en Stata |
| `contraste_Stata_nativo.csv` | Comparación con los comandos nativos de Stata |
| `resultados_R.csv` | Resultados de la ejecución en R |
| `comparacion_R_vs_Stata.csv` | Comparación R frente a Stata por escenario |
| `validacion_externa_epiR.csv` | Comparación con `epiR::epi.tests()` |
| `escenarios.csv` | Lista de escenarios de prueba |

### Escenarios evaluados

| N.º | Escenario | VP, FP, FN, VN | Resultado (R y Stata) |
|---|---|---|---|
| 1 | Caso clínico común | 11, 34, 2, 294 | Resultados normales |
| 2 | `VP = 0` | 0, 5, 3, 10 | OR no definido; aviso |
| 3 | `FP = 0` | 5, 0, 3, 10 | LR+ y OR no definidos; aviso |
| 4 | `FN = 0` | 5, 3, 0, 10 | OR no definido; aviso |
| 5 | `VN = 0` | 5, 3, 2, 0 | LR− y OR no definidos; aviso |
| 6 | Tabla vacía | 0, 0, 0, 0 | Error |
| 7 | Valor negativo | −1, 3, 2, 10 | Error |
| 8 | No entero | 1.5, 3, 2, 10 | Error |
| 9 | Valor ausente | NA, 3, 2, 10 | Error |
| 10 | Texto | "abc", 3, 2, 10 | Error |
| 11 | Tabla balanceada | 10, 10, 10, 10 | OR = 1, LR = 1, Youden = 0 |
| 12 | Recuentos grandes | 1 000 000, 2 000 000, 3 000 000, 4 000 000 | Resultados normales |
| 13 | `VP + FN = 0` | 0, 5, 0, 10 | Sensibilidad, LR+, LR−, Youden y OR no definidos; aviso |
| 14 | `VN + FP = 0` | 5, 0, 3, 0 | Especificidad, LR+, LR−, Youden y OR no definidos; aviso |
| 15 | `VP + FP = 0` | 0, 0, 3, 10 | VPP, LR+ y OR no definidos; aviso |
| 16 | `VN + FN = 0` | 5, 3, 0, 0 | VPN, LR− y OR no definidos; aviso |
| 17 | Nivel de confianza del 90 % | 11, 34, 2, 294 (`conf_level = 0.90` / `level(90)`) | Resultados normales con IC al 90 % |
| 18 | Nivel de confianza no válido | 11, 34, 2, 294 (`conf_level = 1.5` / `level(150)`) | Error |
| 19 | Argumento mal formado | R: `vp = c(11, 12)`; Stata: solo 3 recuentos | Error |

### Comparación R frente a Stata

En los 19 escenarios, R y Stata coinciden: los mismos casos dan error, los mismos dan aviso y los mismos indicadores quedan sin definir. En cada escenario se comparan el estado (ok, aviso o error) y 18 valores (estimaciones, límites de IC, LR+, LR− y Youden), y todos coinciden hasta el cuarto decimal. La mayor diferencia absoluta es de 1,1·10⁻¹⁶, es decir, del orden de la precisión de la aritmética de doble precisión. Stata exporta los resultados con 17 cifras significativas (`%24.17g`). El detalle está en `validacion/comparacion_R_vs_Stata.csv`.

### Referencia externa 1: `epiR`

Se contrastó `epi2x2()` con `epiR::epi.tests(..., method = "wilson")` sobre 13 tablas: 9 sin ceros (entre ellas el caso clínico, la tabla balanceada y la de recuentos grandes) y 4 con una celda igual a 0. En cada tabla se compararon 18 valores, en total 234 comparaciones:

| Resultado | N.º | Comentario |
|---|---:|---|
| Coinciden a 4 decimales | 220 | Diferencia máxima 2,2·10⁻¹⁶ |
| No definidos en ambas herramientas | 10 | `epi2x2` devuelve `NA`; `epiR`, `Inf` o `NA` (LR+ y OR con FP = 0 o FN = 0; LR− con VN = 0) |
| Diferencia por decisión de diseño | 4 | Con VP = 0 o VN = 0, `epiR` da OR = 0 y límite inferior 0; `epi2x2` da `NA` (ver apartado 7) |

Todas las proporciones y sus intervalos de Wilson coinciden también en las tablas con ceros. El detalle está en `validacion/validacion_externa_epiR.csv`.

### Referencia externa 2: comandos nativos de Stata

Se contrastó el comando de Stata con `cii proportions …, wilson` (sensibilidad, especificidad, VPP y VPN con su IC) y con `cci …, woolf` (OR y su IC), con casos = D+ y expuestos = T+, en 5 tablas. Las 75 comparaciones coinciden a 4 decimales (diferencia máxima 4,5·10⁻¹³). El detalle está en `validacion/contraste_Stata_nativo.csv`.

### Cómo reproducirlo

1. Crear una carpeta vacía (que no contenga `epi2x2.ado`) y copiar en ella `comprobacion.do` y `comprobacion.R`.
2. En Stata, fijar esa carpeta como directorio de trabajo y ejecutar el do-file completo:

```stata
do comprobacion.do
```

3. En R, con la misma carpeta como directorio de trabajo, ejecutar el script maestro (instala `remotes`, `epiR` y `epi2x2` si hace falta):

```r
source("comprobacion.R")
```

## 9. Autores y control de versiones

El proyecto se ha desarrollado con Git y GitHub. El historial de commits permite ver la evolución del trabajo y las aportaciones de cada integrante, con su propia cuenta.

| Apellidos, nombre | Usuario de GitHub |
|---|---|
| Suano Gil, Claudia | [clausuan](https://github.com/clausuan) |
| Robledillo Manotas, Daniel | [danierobleman](https://github.com/danierobleman) |
| García de Paz, Paula Cristina | [PaulaCristinaGDP](https://github.com/PaulaCristinaGDP) |
| Valero de Bartolomé, Claudia | [claudv02](https://github.com/claudv02) |
| Carmona García, Pablo | [pcarmo04](https://github.com/pcarmo04) |
| Sánchez Escobar, Sara | [sasanc17](https://github.com/sasanc17) |

Flujo de trabajo: cada integrante trabajó con su propia cuenta, desde Git en el ordenador (`git pull` antes de empezar; `git add`, `git commit` y `git push` al terminar) o desde la interfaz web de GitHub. Para evitar conflictos, cada cambio afectaba a archivos o secciones distintas.

Reparto del trabajo:

- **Claudia Suano:** estructura del repositorio, paquete de R, primera versión del comando de Stata, scripts de validación y README.
- **Daniel Robledillo:** revisión de los scripts de comprobación en R y Stata y actualización final del README.
- **Paula Cristina García:** autoría y licencia, escenarios 13 a 19 y ejecución de la validación completa.
- **Pablo Carmona:** versión 0.1.1 del comando de Stata (detección del valor perdido).
- **Sara Sánchez:** do-file de comprobación definitivo (exportación con 17 cifras, avisos y contraste con `cii`/`cci`).
- **Claudia Valero:** script maestro de comprobación en R.

El primer commit de Daniel se registró con un correo mal configurado (`danierobleman@gmail`), por lo que GitHub no lo asocia a su cuenta; los commits posteriores sí están asociados.

## 10. Referencias

- Brown, L. D., Cai, T. T. y DasGupta, A. (2001). Interval estimation for a binomial proportion. *Statistical Science*, 16(2), 101–133. <https://doi.org/10.1214/ss/1009213286>
- Wilson, E. B. (1927). Probable inference, the law of succession, and statistical inference. *Journal of the American Statistical Association*, 22(158), 209–212.
- Woolf, B. (1955). On estimating the relation between blood group and disease. *Annals of Human Genetics*, 19(4), 251–253.
- Glas, A. S., Lijmer, J. G., Prins, M. H., Bonsel, G. J. y Bossuyt, P. M. M. (2003). The diagnostic odds ratio: a single indicator of test performance. *Journal of Clinical Epidemiology*, 56(11), 1129–1135.
- Deeks, J. J. y Altman, D. G. (2004). Diagnostic tests 4: likelihood ratios. *BMJ*, 329, 168–169.
- Youden, W. J. (1950). Index for rating diagnostic tests. *Cancer*, 3(1), 32–35.
- Stevenson, M. y colaboradores. *epiR: Tools for the Analysis of Epidemiological Data* (paquete de R). <https://cran.r-project.org/package=epiR>
- StataCorp. *Stata Base Reference Manual*: `net`, `ci` (intervalos de confianza para proporciones) y `cc`/`cci` (odds ratio con el método de Woolf).
