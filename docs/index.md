# PATGEN - Pattern Generator for STM32

Welcome to the PATGEN documentation! This site provides comprehensive technical documentation for the Pattern Generator system.

## What is PATGEN?

PATGEN is a pattern generator designed for STM32 platforms that validates embedded firmware and hardware via USB CDC communication. The system comprises:

- **STM32 Firmware**: Modular embedded firmware that interprets commands and controls hardware interfaces
- **Host PC Interface**: CLI/GUI that manages and executes communication patterns

## Quick Start

### New to PATGEN?

1. **[Onboarding Guide](ONBOARDING.md)** - Start here! Complete setup guide for new developers
2. **[Environment Setup](setup/environment.md)** - Configure your development environment
3. **[STM32CubeIDE Setup](setup/stm32cubeide.md)** - Install and configure the IDE
4. **[First Build](setup/stm32cubeide.md#building-the-project)** - Build and flash your first firmware

### Key Resources

- **[Architecture Overview](ARCHITECTURE.md)** - System architecture and module interactions
- **[Communication Protocol](architecture/protocol.md)** - USB CDC protocol specification
- **[Contributors](CONTRIBUTORS.md)** - Meet the team

## System Overview

```mermaid
graph LR
    HOST["Host PC<br/>CLI / GUI"]
    STM32["STM32 Board<br/>Command Manager<br/>+ Peripherals"]

    HOST <-.->|"USB CDC (Serial)<br/>Custom Protocol"| STM32
```

Communication uses a custom protocol over USB serial (CDC mode) with:
- Header: `0xCC` (PC) or `0xDD` (STM32)
- Opcode: Command identifier
- Payload: Command data
- CRC-16-CCITT: Error detection

## Hardware Platform

- **Target Board**: STM32 Nucleo-H753ZI
- **Microcontroller**: STM32H753ZI (ARM Cortex-M7, 480 MHz)
- **Memory**: 2 MB Flash, 1 MB RAM
- **Peripherals**: UART, SPI, I2C, CAN, GPIO, USB CDC

## Development Tools

### Required Tools

| Tool | Purpose | Documentation |
|------|---------|---------------|
| **STM32CubeIDE** | Firmware development & debugging | [Setup Guide](setup/stm32cubeide.md) |
| **Ceedling** | Unit testing framework | [Testing Guide](setup/ceedling.md) |
| **Git** | Version control | [Git Workflow](https://git-scm.com/doc) |
| **pre-commit** | Code quality hooks | [Pre-commit Setup](setup/pre-commit.md) |

### Optional Tools

| Tool | Purpose | Documentation |
|------|---------|---------------|
| **STM32CubeMX** | Peripheral configuration | [Hardware Config](architecture/hardware.md) |
| **MkDocs** | Documentation generation | [MkDocs Guide](https://www.mkdocs.org/) |
| **PuTTY / Tera Term** | Serial terminal | - |

## Documentation Structure

### Getting Started
- [Onboarding](ONBOARDING.md) - Complete onboarding for new developers
- [Environment Setup](setup/environment.md) - Dev environment configuration
- [STM32CubeIDE Installation](setup/stm32cubeide.md) - IDE setup and project import
- [Ceedling Setup](setup/ceedling.md) - Ruby and Ceedling installation
- [Pre-commit Hooks](setup/pre-commit.md) - Code quality hooks and troubleshooting

### Architecture
- [System Architecture](ARCHITECTURE.md) - Complete architectural documentation
- [Architecture Overview](architecture/overview.md) - High-level system design
- [Communication Protocol](architecture/protocol.md) - USB CDC protocol details
- [Hardware Platform](architecture/hardware.md) - STM32H753ZI configuration
- **Module Documentation** - Detailed documentation for all 11 modules:
    - Hardware: [UART](modules/uart.md), [SPI](modules/spi.md), [I2C](modules/i2c.md), [CAN](modules/can.md), [GPIO](modules/gpio.md)
    - Application: [Communication](modules/communication.md), [Command Manager](modules/command_manager.md), [Memory](modules/memory.md), [Flashing](modules/flashing.md), [Monitoring](modules/monitoring.md), [JSON](modules/json.md)

### Development
- [Adding Commands](development/commands.md) - How to add new commands end-to-end

### CI/CD
- [Pipeline Overview](cicd/pipeline.md) - GitLab CI/CD pipeline documentation
- [CI Jobs](cicd/jobs.md) - How to add and modify CI jobs

### Reference
- [Handover Template](HANDOVER_TEMPLATE.md) - Documentation template for tasks
- [Contributors](CONTRIBUTORS.md) - Team roster and roles

## Project Structure

```
patgen_stm32/
├── Core/           # System init, main entry point, app_config.h
├── Modules/        # Functional modules (UART, SPI, I2C, CAN, GPIO, etc.)
├── Drivers/        # STM32 HAL, CMSIS, BSP (DO NOT MODIFY)
├── Libs/           # Third-party libraries
├── Utils/          # Utility functions (CRC, logging, etc.)
├── RTOS/           # RTOS-related code (if applicable)
├── Tests/          # Unit tests (Ceedling)
│   └── test_unit/  # Ceedling project
├── docs/           # MkDocs documentation (this site)
└── scripts/        # Utility scripts (wiki sync, reports)
```

## Key Concepts

### Modular Architecture

PATGEN firmware is organized into functional modules with well-defined interfaces:

- **Communication**: USB CDC interface, frame parsing
- **Command Manager**: Command interpretation and routing
- **Hardware Modules**: UART, I2C, SPI, CAN, GPIO
- **Flashing**: External memory programming
- **Monitoring**: System logging and diagnostics

### Protocol-Based Communication

All communication between PC and STM32 follows a structured protocol:

1. **PC sends command** → Frame with opcode and payload
2. **STM32 processes** → Command Manager routes to module
3. **STM32 responds** → Result or error frame with CRC

### Test-Driven Development

- **Unit tests** for high-level modules (Ceedling/Unity/CMock)
- **Integration tests** on target hardware
- **Mocking** of HAL dependencies for isolated testing

## Common Tasks

### Build Firmware
```bash
# Using STM32CubeIDE: Import project → Build (Ctrl+B)
```

### Run Unit Tests
```bash
cd Tests/test_unit
ceedling test:all          # Run all tests
ceedling gcov:all          # Run with coverage
```

### Flash Firmware
```bash
# Using STM32CubeIDE: Run → Debug As → STM32 MCU Application
```

### Format Code
```bash
# Pre-commit hooks run automatically on commit
# Manual run:
pre-commit run --all-files
```

### Build Documentation
```bash
cd docs
mkdocs build --clean -d public    # Build
mkdocs serve                      # Preview locally
```

## Getting Help

### Documentation Issues

If you find documentation errors or have suggestions:
1. Create an issue in GitLab with label `documentation`
2. Or submit a merge request with your fixes

### Technical Support

- **Architecture questions**: See [ARCHITECTURE.md](ARCHITECTURE.md)
- **Setup issues**: Check [Setup Guides](setup/environment.md)
- **GitLab Issues**: Create an issue for bugs or feature requests

### Contributing

Want to contribute? Great!

1. Read the [Onboarding Guide](ONBOARDING.md)
2. Add yourself to [CONTRIBUTORS.md](CONTRIBUTORS.md)
3. Follow the development workflow in [ARCHITECTURE.md](ARCHITECTURE.md#development-workflow)

## Project Links

- **GitLab Repository**: [[Project URL](https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/)]
- **Issue Tracker**: [[Issues URL](https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/issues)]
- **Wiki**: [[Wiki URL](https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/wikis/home)] (team processes and workflows)
- **CI/CD Pipeline**: [[Pipeline URL](https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/pipelines)]

---

**Last Updated**: 2025-10-31

**Documentation Version**: 1.0.0

For questions or feedback, contact the [project team](CONTRIBUTORS.md).
