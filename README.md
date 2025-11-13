## Project Overview

This project is a pattern generator designed for STM32 platforms. Its goal is to facilitate the creation and execution of communication patterns to validate embedded firmware and hardware via a flexible interface between a PC and a target STM32 board. The tool allows generating command frames, simulating test sequences, monitoring responses, and controlling various communication protocols (UART, I2C, SPI, CAN).

The system is based on a modular embedded firmware and a host software (CLI or GUI) running on the PC to manage and execute patterns. This document describes the global architecture, software modules, exchange protocol, and typical usage scenarios.

## Global System Architecture
The architecture relies on two main entities:
- **Host PC**: Manages and executes communication patterns via a user interface and a frame management engine.
- **STM32 Board**: Runs modular embedded firmware, interprets commands, and acts on physical interfaces.
Communication between the two is via USB serial (CDC mode) using a custom protocol.

## Communication Protocol Specification
The protocol enables the PC to communicate with the STM32 board over USB (CDC interface), sending commands, receiving responses, and ensuring reliable exchanges.

### Protocol Goals
- Send commands from PC to board
- Receive verifiable responses from the board
- Prevent transmission errors using CRC
- Simplify analysis with a consistent frame format
- Allow easy addition of new commands

### Frame Format
| Field         | Size      | Description                                 |
|--------------|-----------|---------------------------------------------|
| Header       | 1 byte    | 0xCC (PC) or 0xDD (STM32), start of frame   |
| Opcode       | 1 byte    | Command number (e.g., UART write, I2C read) |
| Payload Size | 2 bytes   | Number of bytes in payload                   |
| Payload      | N bytes   | Command data                                 |
| CRC          | 2 bytes   | CRC-16-CCITT error check                     |

- Frames from PC start with 0xCC
- Frames from STM32 start with 0xDD
- Each opcode is documented and linked to firmware modules

## STM32 Firmware Architecture
The firmware is organized into functional blocks, each with a specific role and well-defined interfaces. The reference hardware is the STM32 Nucleo-H753ZI board, chosen for its performance and peripheral support.

### Main Functional Blocks
- **Communication**: Reliable USB CDC link, frame parsing, CRC check, response generation
- **Command Manager**: Interprets commands, dispatches to hardware modules (UART, I2C, SPI, CAN, GPIO, Flash, Memory)
- **UART**: Serial communication, configurable parameters, error handling
- **I2C**: Multi-slave support, read/write, error management
- **SPI**: Full/half-duplex, configurable speed/mode, error handling
- **CAN**: Message exchange, hardware filtering, priority management
- **GPIO**: Dynamic pin control, input/output, interrupt configuration
- **Flashing**: Streaming programming of external memory or slave MCU, integrity checks
- **Monitoring**: Centralized event logging, diagnostics, supervision

### SETUP

Prerequisites
- **Toolchain:** Install an ARM GCC toolchain ( `arm-none-eabi-gcc`, `arm-none-eabi-binutils`, `arm-none-eabi-gdb`).
- **Python (optional):** for helper scripts or serial host tools.
- **Ceedling (for unit tests):** Ruby + `ceedling` gem (see Tests/test_unit/project.yml).

Build (firmware)
- STM32CubeIDE (recommended)
	- Import the project into STM32CubeIDE:
		- In STM32CubeIDE choose `File -> Import -> General -> Existing Projects into Workspace` and select the repository root.
		- Alternatively use `File -> Open Projects from File System` and point to the `Debug/` project folder if it contains an Eclipse/IDE project.
	- Build: select the project and click the build button (hammer icon) or `Project -> Build Project`.
	- The IDE will produce the ELF and binaries in its workspace build folder (or in `Debug/` if project files are configured to use that folder).



Unit tests (host-side, Ceedling)
- The repository contains a Ceedling project at `Tests/test_unit/` configured in `project.yml`.
- Prerequisites: Ruby and the `ceedling` gem installed: `gem install ceedling`.
- Run unit tests from the project directory:

	```powershell
	cd Tests\test_unit
	ceedling test:all
	```

- Test artifacts are created in `Tests/test_unit/build/` per Ceedling configuration.

### Pre-commit Hooks Setup

The project uses pre-commit hooks to automatically format code and maintain code quality. The hooks are configured to **exclude STM32 generated files** (`Core/`, `Drivers/BSP/`, HAL drivers, `.ioc` files) to prevent conflicts with STM32CubeMX regeneration.

**Each developer needs to:**

1. **Install pre-commit:**
   ```bash
   pip install pre-commit
   ```

2. **Install the git hooks (one-time setup in your local repo):**
   ```bash
   cd patgen_stm32
   pre-commit install
   ```

3. **That's it!** The hooks will now run automatically on every commit.

**What the hooks do:**
- Format code in `Modules/`, `Utils/`, `Tests/` with clang-format (tabs → 4 spaces)
- Remove trailing whitespace
- Fix end-of-file issues
- Normalize line endings to LF (Unix-style)
- Validate YAML syntax
- Block files larger than 500 KB
- Skip formatting for `Core/`, `Drivers/BSP/`, and STM32 generated files

**Manual run (optional):**
```bash
# Run on all files
pre-commit run --all-files

# Run on staged files only
pre-commit run
```

## Documentation

### Technical Documentation (MkDocs)

Complete technical documentation is available at:

**📚 [PATGEN Documentation](https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/)**

The documentation includes:
- Architecture overview and system design
- Development environment setup guides
- Communication protocol specification
- Testing strategy and guides
- CI/CD pipeline documentation

### GitLab Wiki

Team processes and workflows are documented in the GitLab Wiki:

**📖 [PATGEN Wiki](https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/wikis/home)**

### Local Documentation

You can also browse the documentation locally:
```bash
pip install mkdocs mkdocs-material mkdocs-git-revision-date-localized-plugin
mkdocs serve
# Open http://127.0.0.1:8000 in your browser
```
