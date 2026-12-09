# epi2x2 - Herramienta Epidemiologica Dual (R + Stata)

Practica II (Temas 9 y 10) - Software para la Gestion de Bases de Datos.

## Descripcion y objetivo
TODO

## Organizacion del repositorio
```
practica2/
├── r/        # paquete de R
├── stata/    # comando de Stata (.ado, .sthlp, .pkg, stata.toc)
├── tests/    # escenarios de prueba comunes
└── docs/     # memoria y documentacion
```

## Instalacion

### R
```r
install.packages("remotes")
remotes::install_github("clausuan/practica2", subdir = "r")
library(epi2x2)
epi2x2(vp = 11, fp = 34, fn = 2, vn = 294)
```

### Stata
```stata
net install epi2x2, from("https://raw.githubusercontent.com/clausuan/practica2/main/stata/") replace
epi2x2 11 34 2 294
```

## Argumentos y resultados
TODO

## Indicadores y metodos de IC
TODO

## Justificacion metodologica
TODO

## Validacion y casos limite
TODO (ver `tests/escenarios.csv`)

## Comparacion R vs Stata
TODO

## Referencia externa de validacion
TODO

## Referencias
TODO

## Desarrollo y control de versiones
TODO
