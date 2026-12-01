<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

Este proyecto implementa un modulador Sigma-Delta digital MASH de tercer orden. Recibe una palabra de entrada principal de 8 bits (`x_in[7:0]`) en los pines `ui[7:0]` y una entrada adicional de 2 bits (`np[1:0]`) en los pines bidireccionales `uio[1:0]`. El sistema procesa los datos mediante tres etapas acumuladoras en cascada con retroalimentación de error y genera la salida modulada de 3 bits (`y_out[2:0]`), los acarreos individuales (`a`, `b`, `c`) y el residuo de error de 8 bits (`E_out[7:0]`).

## How to test

1. Aplicar un pulso de reinicio en bajo (`rst_n = 0`) durante al menos 10 ciclos de reloj y luego mantener `rst_n = 1` y `ena = 1`.
2. Configurar los pines bidireccionales `uio[1:0]` como entradas para el valor de `np` (entre 0 y 3) y aplicar un valor digital constante o variable de 8 bits en `ui[7:0]` (`x_in`).
3. Aplicar una señal de reloj en `clk` y observar la secuencia modulada en `uo[2:0]` (`y_out`), los bits de acarreo en `uo[5:3]` y el error acumulado en `uo[7:6]` junto con `uio[7:2]`.

## External hardware

No se requiere hardware externo adicional; opcionalmente se pueden conectar analizadores lógicos o LEDs a las salidas `uo` y `uio[7:2]` para visualizar la modulación.
