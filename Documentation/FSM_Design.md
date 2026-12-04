# Finite State Machine Design

## 1. Introduction

The railway level crossing controller uses a Finite State Machine (FSM) to control the railway gate, warning LEDs and buzzer according to train detection signals and gate position feedback.

A Moore FSM architecture is selected, where the control commands are determined by the current state.

## 2. State Definitions

| State | Binary Encoding | Description |
|---|---|---|
| IDLE | 000 | Normal operating condition |
| WARNING | 001 | Approaching train detected |
| CLOSING | 010 | Railway gate closing |
| TRAIN_PASSING | 011 | Railway gate remains closed |
| OPENING | 100 | Railway gate opening |
| SAFE_STOP | 101 | Reset or fault condition |

## 3. State Transition Table

| Current State | Transition Condition | Next State |
|---|---|---|
| IDLE | Sensor 1 detects a train | WARNING |
| WARNING | Warning timer completed | CLOSING |
| CLOSING | Gate closed confirmed | TRAIN_PASSING |
| TRAIN_PASSING | Entire train clearance confirmed | OPENING |
| OPENING | Gate fully opened and no new train detected | IDLE |
| OPENING | New approaching train detected | CLOSING |
| Any State | Reset or detected fault | SAFE_STOP |
| SAFE_STOP | Supervised recovery and verified clear crossing | OPENING |

The controller remains in its current state when no valid transition condition exists. Reset and fault conditions have the highest priority.

## 4. Output Table

| State | Gate Control | Red LED | Green LED | Buzzer |
|---|---|---|---|---|
| IDLE | 0 | 0 | 1 | 0 |
| WARNING | 0 | 1 | 0 | 1 |
| CLOSING | 1 | 1 | 0 | 1 |
| TRAIN_PASSING | 1 | 1 | 0 | 1 |
| OPENING | 0 | 1 | 0 | 0 |
| SAFE_STOP | 1 | 1 | 0 | 1 |

Gate control values:

- 0 = Open command
- 1 = Close command

## 5. Timing Requirements

- Initial warning duration: 3 seconds.
- Gate movement completion: Confirmed using limit switches.
- Gate opening: Only after complete train clearance.
- Green LED activation: Only after gate opening is confirmed.

The warning duration will be configurable using a Verilog parameter.

## 6. Train Clearance Logic

The exit sensor must first detect the train and then confirm its departure. A single exit detection signal must not immediately open the gate.

For the educational prototype, the train is assumed to be a continuous detectable object travelling in one direction, with only one train present at a time.

## 7. Safety Conditions

- Red and green LEDs must not be active simultaneously.
- The gate must not open while the train occupies the crossing.
- A new approaching train during gate opening must trigger gate closure.
- Reset and detected faults must command a stop condition.
- Contradictory gate-position signals and gate movement timeouts must trigger SAFE_STOP.
- Recovery from SAFE_STOP requires supervised clearance confirmation.

## 8. Implementation Method

The FSM will be implemented using Verilog HDL with:

- State registers
- Sequential logic
- Combinational logic
- Case statements
- Coun