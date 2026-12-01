# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_project(dut):
    dut._log.info("Start")

    # Reloj a 100 KHz (periodo de 10 us)
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    # 1. Secuencia de Reset (activo en bajo)
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    # Verificar que la dirección de los pines bidireccionales sea correcta (11111100 = 0xFC)
    assert int(dut.uio_oe.value) == 0b11111100, f"uio_oe esperado 0xFC, obtenido {dut.uio_oe.value}"

    # 2. Estimular el modulador MASH
    dut._log.info("Probando modulador MASH")
    x_in_val = 64   # Valor de entrada (ej. 64 de 255)
    np_val = 1      # Valor de np (solo 2 bits: 0, 1, 2 o 3)

    dut.ui_in.value = x_in_val
    dut.uio_in.value = np_val & 0x03  # Asegura escribir solo en los bits [1:0]

    # Ejecutar 20 ciclos de reloj para observar la modulación
    for ciclo in range(20):
        await ClockCycles(dut.clk, 1)
        
        uo = int(dut.uo_out.value)
        uio = int(dut.uio_out.value)

        # Extraer cada señal según el mapeo de pines de info.yaml
        y_out = uo & 0x07
        a = (uo >> 3) & 0x01
        b = (uo >> 4) & 0x01
        c = (uo >> 5) & 0x01
        e_out_bajo = (uo >> 6) & 0x03
        e_out_alto = (uio >> 2) & 0x3F
        e_out = (e_out_alto << 2) | e_out_bajo

        dut._log.info(
            f"Ciclo {ciclo:02d} | y_out={y_out} | a={a} b={b} c={c} | E_out={e_out}"
        )

        # Verificar que las salidas no tengan estados indeterminados (X o Z)
        assert dut.uo_out.value.is_resolvable
        assert dut.uio_out.value.is_resolvable
