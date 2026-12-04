# FPGA-Based Automatic Railway Level Crossing Controller

## 1. Project Introduction

This project aims to design and implement an automatic railway level crossing controller using FPGA technology and Verilog HDL. The system detects approaching trains and automatically controls the railway gate, warning lights and buzzer.

## 2. Project Objectives

- Detect approaching and departing trains using sensors.
- Automatically control the railway gate.
- Provide visual and audible warnings.
- Implement control logic using a Finite State Machine (FSM).
- Verify the system using Verilog simulation.
- Implement an educational hardware prototype using an FPGA.

## 3. Input Signals

| Signal | Description |
|---|---|
| clk | System clock |
| reset | System reset |
| sensor1 | Approaching train detection |
| sensor2 | Exit train detection |
| gate_closed | Gate closed confirmation |
| gate_opened | Gate opened confirmation |

## 4. Output Signals

| Signal | Description |
|---|---|
| gate_control | Gate opening and closing command |
| red_light | Stop signal for road vehicles |
| green_light | Proceed signal for road vehicles |
| buzzer | Audible warning signal |

## 5. Functional Requirements

- FR01: Detect an approaching train.
- FR02: Activate the red light and buzzer before closing the gate.
- FR03: Automatically close the railway gate.
- FR04: Keep the gate closed while the train passes.
- FR05: Confirm that the entire train has cleared the crossing.
- FR06: Automatically open the railway gate after safe clearance.
- FR07: Activate the green light only after confirming that the gate is fully open.
- FR08: Maintain a safe stop condition during reset or detected faults.

## 6. Non-Functional Requirements

- Reliable operation.
- Predictable response time.
- Low hardware complexity.
- Modular HDL design.
- Easy maintenance and testing.

## 7. Technologies

- Verilog HDL
- FPGA
- Finite State Machine
- Icarus Verilog
- GTKWave
- VS Code
- Git and GitHub

## 8. Project Scope

The project implements a single-track, single-direction educational railway crossing prototype using two train detection sensors and one automatic gate. It is not intended for use in an operational railway system.