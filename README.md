# Hardware Design

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue)
![Vivado](https://img.shields.io/badge/Tool-Vivado-orange)
![FPGA](https://img.shields.io/badge/FPGA-Nexys%20A7--100T-green)
![License](https://img.shields.io/badge/License-MIT-yellow)

Verilog HDL designs and testbenches covering digital logic, arithmetic units, memory structures, and FPGA-oriented system integration.

The projects are numbered in the order they were developed, progressing from basic building blocks to integrated top-level systems.

---

## Toolchain

| Item | Details |
|---|---|
| Language | Verilog HDL |
| Simulation / Synthesis | Xilinx Vivado |
| Target board | Digilent Nexys A7-100T |

---

## Project Index

### Basic Building Blocks

| # | Project | Description | Design | Testbench |
|---|---|---|---|---|
| 01 | FSM Divider | Finite-state-machine based divider | [01-fsm-divider](./01-fsm-divider) | included in folder |
| 02 | Data Control | Data control module | [02-data_control.v](./02-data_control.v) | [02-tb_data_control.v](./02-tb_data_control.v) |
| 03 | RAM | Memory design | [03-RAM_Design.v](./03-RAM_Design.v) | [03-tb_RAM_Design.v](./03-tb_RAM_Design.v), [03-tb_ram_design_new.v](./03-tb_ram_design_new.v) |
| 21 | Dual-Port RAM | Dual-port memory design | [21-Verilog_Dual_port_RAM.v](./21-Verilog_Dual_port_RAM.v) | - |

### LFSR

| # | Project | Description | Design | Testbench |
|---|---|---|---|---|
| 04 | LFSR | Linear feedback shift register and an extended LFSR system | [04-LFSR.v](./04-LFSR.v), [04-new_lfsr_system.v](./04-new_lfsr_system.v) | [04-tb_LFSR.v](./04-tb_LFSR.v), [04-tb_new_lfsr_system.v](./04-tb_new_lfsr_system.v) |
| 22 | Floating-Point LFSR | LFSR producing floating-point values | [22-Verilog_floating_point_LFSR.v](./22-Verilog_floating_point_LFSR.v) | [22-Verilog_tb_floating_point_LFSR.v](./22-Verilog_tb_floating_point_LFSR.v) |
| 23 | LFSR Float Range Generator | Floating-point random values within a given range | [23-Verilog_lfsr_float_range_generator.v](./23-Verilog_lfsr_float_range_generator.v) | - |

### Arithmetic Units

| # | Project | Description | Design | Testbench |
|---|---|---|---|---|
| 06 | FSM Multiplier | FSM-based multiplier | [06-fsm_multiplier.v](./06-fsm_multiplier.v) | [06-tb_fsm_multiplier.v](./06-tb_fsm_multiplier.v) |
| 20 | Multiplier | Multiplier design | [20-Verilog_Multiplier.v](./20-Verilog_Multiplier.v) | [20-tb_Multiplier.v](./20-tb_Multiplier.v) |
| 11 | Matrix Multiplication | Matrix multiplication module | [11-matrix_multiplication.v](./11-matrix_multiplication.v) | [11-tb_matrix_multiplication.v](./11-tb_matrix_multiplication.v) |
| 12 | Matrix ALU | ALU used by the matrix multiplication | [12-ALU_for_matrix_multiplication.v](./12-ALU_for_matrix_multiplication.v) | - |
| 18 | 8-bit ALU | Eight-bit ALU design | [18-verilog_eight_bit_ALU_design.v](./18-verilog_eight_bit_ALU_design.v) | - |
| 19 | ALU | ALU design | [19-Verilog_ALU_Design.v](./19-Verilog_ALU_Design.v) | [19-Verilog_tb_ALU_Design.v](./19-Verilog_tb_ALU_Design.v) |

### Floating-Point IP

| # | Project | Description | Design | Testbench |
|---|---|---|---|---|
| 16 | Floating-Point IP | Floating-point arithmetic core | [16-Verilog_FP_ip.v](./16-Verilog_FP_ip.v) | [16-Verilog_tb_FP_ip.v](./16-Verilog_tb_FP_ip.v) |
| 17 | Floating-Point Square Root | Floating-point square root core | [17-Verilog_fp_ip_sqrt.v](./17-Verilog_fp_ip_sqrt.v) | [17-Verilog_tb_fp_ip_sqrt.v](./17-Verilog_tb_fp_ip_sqrt.v) |

### FIFO

| # | Project | Description | Design | Testbench |
|---|---|---|---|---|
| 13 | FIFO | First-in first-out buffer | [13-FIFO.v](./13-FIFO.v) | - |
| 14 | LFSR-FIFO Error Detection | Error detection built on LFSR and FIFO | [14-verilog_lfsr_fifo_error_detection.v](./14-verilog_lfsr_fifo_error_detection.v) | - |
| 15 | Verilog FIFO | FIFO implementation with testbench | [15-verilog_fifo.v](./15-verilog_fifo.v) | [15_tb_verilog_fifo.v](./15_tb_verilog_fifo.v) |

### Integrated Top-Level Systems

| # | Project | Description | Design | Testbench |
|---|---|---|---|---|
| 05 | RAM + LFSR | Top module combining RAM and LFSR | [05-TOP_RAM_LFSR.v](./05-TOP_RAM_LFSR.v) | - |
| 09 | LFSR + Multiplier | Top module combining LFSR and multiplier ([07](./07-lfsr_for_top_modul.v), [08](./08-multiplier_for_top_modul.v) are its sub-modules) | [09-top_modul_lfsr_multiplier.v](./09-top_modul_lfsr_multiplier.v) | [09-tb_top_modul_lfsr_multiplier.v](./09-tb_top_modul_lfsr_multiplier.v) |
| 10 | LFSR + RAM + Multiplier | Top module combining LFSR, RAM and multiplier | [10-top_modul_lfsr_ram_multiplier.v](./10-top_modul_lfsr_ram_multiplier.v) | [10-tb_top_modul_lfsr_ram_multiplier.v](./10-tb_top_modul_lfsr_ram_multiplier.v) |

---

## How to Run a Simulation

1. Create a new project in Xilinx Vivado.
2. Add the design file(s) of a project as **Design Sources**.
3. Add the matching testbench as a **Simulation Source** and set it as the simulation top.
4. Select **Run Simulation → Run Behavioral Simulation**.
5. Check the Tcl Console and the waveform window for the results.

---

## Author

**Halil İbrahim Onur**
Electrical-Electronics Engineering student, Mersin University

Focus areas: FPGA hardware development, digital system design, Verilog HDL, RTL architecture.

---

## License

This project is licensed under the [MIT License](./LICENSE).
