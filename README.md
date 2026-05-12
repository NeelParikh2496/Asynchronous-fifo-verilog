# Asynchronous FIFO Design in Verilog/SystemVerilog

## Overview

Designed and verified a dual-clock asynchronous FIFO using Verilog HDL and SystemVerilog layered verification techniques.

The FIFO supports independent read and write clock domains and implements Gray-code pointer synchronization for reliable clock-domain crossing (CDC).

---

## Key Features

- Dual-clock asynchronous FIFO
- Gray-code pointer synchronization
- Two-flop synchronizers for CDC
- Full and empty flag generation
- Simultaneous read/write support
- Layered SystemVerilog verification environment
- Mailbox-based communication
- Scoreboard-based checking
- RTL waveform verification

---

## FIFO Architecture

The FIFO architecture consists of:

- FIFO memory
- Write pointer handler
- Read pointer handler
- Gray-code conversion logic
- Dual-flop synchronizers
- Full/empty detection logic

---

## Gray-Code Synchronization

Gray-code pointers are used to minimize metastability during clock-domain crossing.

```text
Gray = Binary ^ (Binary >> 1)
```

---

## Verification Methodology

Implemented a layered SystemVerilog testbench containing:

- Generator
- Driver
- Monitor
- Scoreboard
- Mailbox
- Interface
- Environment

The design was verified for:

- FIFO full condition
- FIFO empty condition
- Simultaneous read/write
- Pointer rollover
- CDC synchronization

---

## Simulation Waveform

![Waveform](waveform/async_fifo_waveform.png)

---

## Tools Used

- Verilog HDL
- SystemVerilog
- Siemens QuestaSim
- EDA Playground
- EPWave

---

## Future Improvements

- Parameterized FIFO depth and width
- SystemVerilog assertions
- Functional coverage
- UVM-based verification

---

## Repository Structure

```text
rtl/        -> RTL design files
tb/         -> SystemVerilog layered testbench
waveform/   -> Simulation waveform screenshots
```
