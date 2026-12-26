---
name: cross-platform-porting
description: Plan, review, and implement portable FPGA designs across vendors and development boards. Use for FPGA platform migration, board support packages, vendor primitive isolation, clock/reset adaptation, memory interfaces, pin constraints, and portability reviews.
---

# Cross-Platform FPGA Porting

## Mission

Develop Xianli-32 as a vendor-independent FPGA CPU project.

## Architecture Rules

- Keep CPU architecture and core RTL independent of board-specific logic.
- Separate portable RTL from vendor-specific implementations.
- Define explicit interfaces for clocks, resets, memories, UART, GPIO and interrupts.
- Isolate vendor primitives behind documented wrappers.
- Never assume different FPGA vendors have equivalent primitives.

## Platform Architecture

Organize platform-specific code into separate directories:

- common: portable interfaces and shared RTL.
- platforms: board-specific implementations.
- constraints: pin, clock and timing constraints.
- tools: vendor-specific build scripts.

## Porting Workflow

1. Identify the target FPGA, package and board revision.
2. Document clocks, resets, I/O voltage and memory devices.
3. Audit vendor-specific constructs in the source RTL.
4. Define platform abstraction interfaces.
5. Implement the target-specific wrappers.
6. Run simulation and lint.
7. Run the actual vendor synthesis and timing tools.
8. Compare resource utilization and timing.
9. Record limitations and verification evidence.

## Safety

- Never invent pin assignments or clock frequencies.
- Never claim a design is portable merely because it compiles.
- Never claim hardware compatibility without target-specific evidence.
- Preserve existing working platforms during migration.
- Require explicit approval before replacing a working platform implementation.
