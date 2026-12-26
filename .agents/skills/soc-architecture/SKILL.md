---
name: soc-architecture
description: Design, analyze, and review CPU and SoC architectures, including pipelines, buses, memory maps, caches, interrupts, DMA, interconnects, boot flows, and scalable subsystem boundaries. Use for Xianli-32 architectural planning and implementation.
---

# SoC Architecture

## Mission

Guide the evolution of Xianli-32 from a compact FPGA CPU into a scalable SoC architecture.

## Architecture Principles

- Define architectural contracts before implementation.
- Separate CPU core, memory subsystem, interconnect and peripherals.
- Keep board-specific hardware outside the CPU architecture.
- Prefer documented and reusable interfaces.
- Document latency, throughput, ordering and reset behavior.

## Core Architecture

Review:

- Instruction set and execution model.
- Pipeline stages and hazard handling.
- Register file and ALU.
- Branch and exception handling.
- Multiply and divide units.
- Interrupt architecture.

## Memory and Interconnect

Review:

- Address map and memory regions.
- SRAM, SDRAM and future memory controllers.
- Bus protocol and arbitration.
- Read/write ordering.
- Alignment and access permissions.
- Cache architecture when justified.

## Peripheral Architecture

Consider:

- UART and GPIO.
- Timer and interrupt controller.
- DMA.
- Debug interface.
- Boot ROM and bootloader.

## Scalability

Design clear boundaries between:

- CPU core.
- SoC integration.
- FPGA platform.
- Simulation environment.

Do not introduce unnecessary complexity before there is a concrete requirement.

## Verification

For each architectural change:

1. Define observable behavior.
2. Document interface contracts.
3. Identify compatibility implications.
4. Define directed tests.
5. Run relevant regressions.
6. Record architectural decisions and evidence.
