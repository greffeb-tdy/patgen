# PATGEN Architecture

This document describes the overall architecture of the PATGEN (Pattern Generator) system, including the communication protocol, firmware structure, and module interactions.

## Table of Contents

- [System Overview](#system-overview)
- [Communication Protocol](#communication-protocol)
- [Firmware Architecture](#firmware-architecture)
- [Directory Structure](#directory-structure)
- [Module Descriptions](#module-descriptions)
- [Development Workflow](#development-workflow)

## System Overview

PATGEN is a pattern generator designed for STM32 platforms that facilitates validation of embedded firmware and hardware through a flexible interface between a host PC and an STM32 board.

### Architecture Components

```mermaid
graph LR
    subgraph Host["Host PC"]
        CLI["CLI / GUI"]
        Frame["Frame Manager"]
    end

    subgraph STM32["STM32 Board"]
        CMD["Command Mgr"]
        MOD["Modules"]
        PERIPH["Peripherals<br/>UART / SPI / I2C<br/>CAN / GPIO"]
    end

    CLI -.->|"USB CDC (Serial)"| CMD
    Frame -.->|"Custom Protocol<br/>(Header+CRC)"| CMD
    CMD --> MOD
    MOD --> PERIPH
```

### Key Features

- **Bidirectional Communication**: PC sends commands, STM32 responds
- **Protocol-based**: Custom framing with CRC-16-CCITT error detection
- **Modular Design**: Each peripheral has dedicated module with clean interface
- **Test Pattern Generation**: Execute communication sequences for validation
- **Real-time Monitoring**: Log events, diagnostics, and system supervision

## Communication Protocol

### Protocol Goals

- Send commands from PC to STM32 board
- Receive verifiable responses from the board
- Prevent transmission errors using CRC
- Maintain consistent frame format for easy debugging
- Support extensibility for new commands

### Frame Format

All frames (PC→STM32 and STM32→PC) follow this structure:

| Field            | Size      | Description                                    |
|------------------|-----------|------------------------------------------------|
| **Header**       | 1 byte    | `0xCC` (PC) or `0xDD` (STM32) - frame start    |
| **Opcode**       | 1 byte    | Command identifier (e.g., UART write, I2C read)|
| **Payload Size** | 2 bytes   | Number of bytes in payload (little-endian)     |
| **Payload**      | N bytes   | Command-specific data                          |
| **CRC**          | 2 bytes   | CRC-16-CCITT checksum (polynomial 0x1021)      |

### Frame Direction

- **PC → STM32**: Header = `0xCC`
- **STM32 → PC**: Header = `0xDD`

### Example Frame

**Command**: UART Write (opcode `0x10`), send 3 bytes: `[0x41, 0x42, 0x43]` ("ABC")

```mermaid
flowchart LR
    A["Header<br/>0xCC<br/>(1 byte)"]
    B["Opcode<br/>0x10<br/>(1 byte)"]
    C["Payload Size<br/>0x03 0x00<br/>(2 bytes)"]
    D["Payload<br/>0x41 0x42 0x43<br/>(3 bytes)"]
    E["CRC<br/>XX XX<br/>(2 bytes)"]

    A --> B --> C --> D --> E
```

### CRC Calculation

- **Algorithm**: CRC-16-CCITT
- **Polynomial**: 0x1021
- **Initial value**: 0xFFFF
- **Computed over**: Header + Opcode + Payload Size + Payload
- **Position**: Last 2 bytes of frame

## Firmware Architecture

The STM32 firmware is organized into functional modules with well-defined interfaces. The target hardware is the **STM32 Nucleo-H753ZI board** (STM32H753ZI microcontroller).

### Architectural Layers

```mermaid
graph TB
    subgraph APP["Application Layer"]
        CMD["Command Mgr"]
        FLASH["Flashing"]
        MON["Monitoring"]
    end

    subgraph COMM["Communication Module"]
        CDC["USB CDC, Frame Parsing, CRC"]
    end

    subgraph HW["Hardware Modules"]
        UART["UART"]
        I2C["I2C"]
        SPI["SPI"]
        CAN["CAN"]
        GPIO["GPIO"]
    end

    subgraph HAL["HAL / BSP Layer"]
        DRIVERS["ST HAL Drivers, BSP"]
    end

    subgraph HARDWARE["Hardware"]
        MCU["STM32H753ZI Peripherals"]
    end

    CMD --> CDC
    FLASH --> CDC
    MON --> CDC
    CDC --> UART
    CDC --> I2C
    CDC --> SPI
    CDC --> CAN
    CDC --> GPIO
    UART --> DRIVERS
    I2C --> DRIVERS
    SPI --> DRIVERS
    CAN --> DRIVERS
    GPIO --> DRIVERS
    DRIVERS --> MCU
```

### Core Functional Blocks

#### Communication Module
- **Purpose**: Reliable USB CDC link between PC and STM32
- **Responsibilities**:
  - Receive frames via USB CDC
  - Parse frame structure (header, opcode, size, payload)
  - Validate CRC
  - Pass commands to Command Manager
  - Send responses back to PC

#### Command Manager
- **Purpose**: Central command dispatcher
- **Responsibilities**:
  - Interpret opcodes
  - Route commands to appropriate hardware modules
  - Manage command queue
  - Return results and error codes

#### Hardware Modules

| Module | Purpose | Features |
|--------|---------|----------|
| **UART** | Serial communication | Configurable baud rate, parity, stop bits; TX/RX buffers |
| **I2C** | Inter-IC communication | Multi-slave support, 7/10-bit addressing, read/write transactions |
| **SPI** | Synchronous serial | Full/half duplex, configurable clock, master/slave modes |
| **CAN** | Controller Area Network | Message filtering, priority management, error handling |
| **GPIO** | General-purpose I/O | Dynamic pin control, input/output, interrupt configuration |
| **Memory** | Storage management | RAM, Flash, NOR Flash access and management |
| **Flashing** | Programming interface | Stream programming for external memory/slave MCU |
| **Monitoring** | System supervision | Centralized event logging, diagnostics, error tracking |

## Directory Structure

```
patgen_stm32/
├── Core/                   # System initialization, main entry point
│   ├── Inc/                # Core headers
│   │   ├── main.h
│   │   ├── app_config.h    # Global configuration macros
│   │   └── stm32h7xx_hal_conf.h
│   └── Src/                # Core source
│       ├── main.c          # Main entry point
│       ├── system_stm32h7xx.c  # Clock configuration
│       └── stm32h7xx_it.c  # Interrupt handlers
│
├── Modules/                # Functional modules
│   ├── Communication/      # USB CDC interface
│   ├── CommandManager/     # Command interpretation
│   ├── UART/              # Serial communication
│   ├── I2C/               # I2C interface
│   ├── SPI/               # SPI interface
│   ├── CAN/               # CAN interface
│   ├── GPIO/              # GPIO control
│   ├── Memory/            # Memory management
│   ├── Flashing/          # Programming interface
│   └── Monitoring/        # System monitoring
│
├── Drivers/                # ST-provided drivers (DO NOT MODIFY)
│   ├── STM32H7xx_HAL_Driver/  # Hardware Abstraction Layer
│   ├── CMSIS/              # ARM CMSIS
│   └── BSP/                # Board Support Package
│
├── Libs/                   # Third-party libraries
│   └── (JSON parser, utilities, etc.)
│
├── Utils/                  # Utility functions
│   └── (CRC, logging, helpers)
│
├── RTOS/                   # RTOS-related code (if applicable)
│   └── (FreeRTOS tasks, queues)
│
├── Tests/                  # Testing infrastructure
│   ├── test_unit/          # Ceedling unit tests
│   │   ├── project.yml     # Ceedling configuration
│   │   ├── test/           # Test files (test_*.c)
│   │   └── build/          # Test artifacts
│   └── test_integration/   # Integration tests (future)
│
├── docs/                   # MkDocs documentation
│   ├── mkdocs.yml          # MkDocs configuration
│   ├── index.md            # Documentation homepage
│   └── (architecture/, setup/, development/, etc.)
│
└── scripts/                # Utility scripts
    ├── sync_docs_to_wiki.sh
    └── generate_weekly.sh
```

### File Categories

#### ✅ User-Modifiable Files
- `Modules/**/*` - All module implementations
- `Utils/**/*` - Utility functions
- `Tests/**/*` - All test code
- `docs/**/*` - Documentation
- `Core/Inc/app_config.h` - Application configuration
- **USER CODE sections** in `Core/Src/*.c` (between `/* USER CODE BEGIN */` and `/* USER CODE END */`)

#### ❌ Do Not Modify
- `Drivers/STM32H7xx_HAL_Driver/**/*` - ST HAL library
- `Drivers/CMSIS/**/*` - ARM CMSIS
- `Drivers/BSP/**/*` - Board support package
- **Generated code** outside USER CODE sections in `Core/`

#### ⚠️ Regenerated by STM32CubeMX
- `Core/Src/main.c` (outside USER CODE sections)
- `Core/Src/system_stm32h7xx.c`
- `Core/Inc/stm32h7xx_hal_conf.h`
- Linker script: `STM32H753ZITX_FLASH.ld`

## Module Descriptions

!!! note "Detailed Module Documentation"
    For comprehensive documentation of each module including API reference, configuration details, usage examples, error handling, and testing strategies, please see the dedicated module documentation:

    **Hardware Modules:**

    - [UART Module](modules/uart.md) - Serial communication
    - [SPI Module](modules/spi.md) - Synchronous serial interface
    - [I2C Module](modules/i2c.md) - Multi-slave communication
    - [CAN Module](modules/can.md) - Controller Area Network
    - [GPIO Module](modules/gpio.md) - Digital I/O control

    **Application Modules:**

    - [Communication Module](modules/communication.md) - USB CDC interface
    - [Command Manager Module](modules/command_manager.md) - Command dispatcher
    - [Memory Module](modules/memory.md) - Storage management
    - [Flashing Module](modules/flashing.md) - Programming interface
    - [Monitoring Module](modules/monitoring.md) - System supervision
    - [JSON Module](modules/json.md) - JSON file parsing and execution

### Communication Module

**Location**: `Modules/Communication/`

**Purpose**: Manage USB CDC communication with the host PC.

**Key Functions**:
- `Communication_Init()` - Initialize USB CDC
- `Communication_ReceiveFrame()` - Receive and parse incoming frame
- `Communication_SendResponse()` - Send response frame to PC
- `Communication_ValidateCRC()` - Verify frame CRC

**Dependencies**: USB CDC HAL driver, CRC utility

---

### Command Manager

**Location**: `Modules/CommandManager/`

**Purpose**: Dispatch commands to appropriate hardware modules.

**Key Functions**:
- `CommandManager_Init()` - Initialize command handling
- `CommandManager_ProcessCommand()` - Parse opcode and route to module
- `CommandManager_RegisterHandler()` - Register opcode handlers
- `CommandManager_SendAck()` - Send acknowledgment/error response

**Command Flow**:
1. Receive opcode from Communication module
2. Look up handler in opcode table
3. Invoke module function (UART_Write, SPI_Transfer, etc.)
4. Return result to Communication module

---

### UART Module

**Location**: `Modules/UART/`

**Purpose**: Serial communication interface.

**Configuration**:
- Baud rate: 9600 - 115200 bps (configurable)
- Data bits: 7, 8
- Parity: None, Even, Odd
- Stop bits: 1, 2

**Key Functions**:
- `UART_Init()` - Initialize UART peripheral
- `UART_Configure()` - Set baud rate, parity, etc.
- `UART_Transmit()` - Send data
- `UART_Receive()` - Receive data
- `UART_GetStatus()` - Check for errors (overrun, framing, etc.)

---

### I2C Module

**Location**: `Modules/I2C/`

**Purpose**: I2C master interface for communication with slave devices.

**Features**:
- Multi-slave support
- 7-bit and 10-bit addressing
- Standard (100 kHz) and Fast (400 kHz) modes

**Key Functions**:
- `I2C_Init()` - Initialize I2C peripheral
- `I2C_Write()` - Write data to slave
- `I2C_Read()` - Read data from slave
- `I2C_WriteRead()` - Combined write-then-read transaction

---

### SPI Module

**Location**: `Modules/SPI/`

**Purpose**: SPI master/slave interface.

**Features**:
- Full-duplex and half-duplex modes
- Configurable clock speed
- Master or slave mode
- Configurable polarity/phase (CPOL/CPHA)

**Key Functions**:
- `SPI_Init()` - Initialize SPI peripheral
- `SPI_Configure()` - Set clock speed, mode, etc.
- `SPI_Transfer()` - Transmit and receive data
- `SPI_TransmitOnly()` - Transmit-only operation

---

### GPIO Module

**Location**: `Modules/GPIO/`

**Purpose**: Dynamic GPIO control.

**Key Functions**:
- `GPIO_Init()` - Initialize GPIO pin
- `GPIO_SetPin()` - Set pin high
- `GPIO_ClearPin()` - Set pin low
- `GPIO_TogglePin()` - Toggle pin state
- `GPIO_ReadPin()` - Read pin state
- `GPIO_ConfigureInterrupt()` - Configure pin interrupt (EXTI)

---

### Flashing Module

**Location**: `Modules/Flashing/`

**Purpose**: Program external memory or slave MCU via streaming.

**Features**:
- Streaming programming (receive chunks, program incrementally)
- Integrity verification (CRC check)
- Erase before write
- Progress reporting

**Key Functions**:
- `Flashing_EraseMemory()` - Erase target memory
- `Flashing_WriteChunk()` - Write data chunk
- `Flashing_VerifyIntegrity()` - Verify CRC after programming

---

### Monitoring Module

**Location**: `Modules/Monitoring/`

**Purpose**: Centralized event logging and diagnostics.

**Features**:
- Event categorization (INFO, WARNING, ERROR)
- Timestamped logs
- Circular buffer for efficient storage
- Integration with Communication module for log retrieval

**Key Functions**:
- `Monitoring_Init()` - Initialize monitoring system
- `Monitoring_LogEvent()` - Log an event
- `Monitoring_GetLogs()` - Retrieve logs
- `Monitoring_ClearLogs()` - Clear log buffer

## Development Workflow

### Adding a New Command

1. **Define Opcode**: Add new opcode constant to `CommandManager/opcodes.h`
   ```c
   #define CMD_NEW_FEATURE  0x30
   ```

2. **Implement Handler**: Create handler function in appropriate module
   ```c
   // In Modules/NewFeature/new_feature.c
   void NewFeature_Execute(uint8_t *payload, uint16_t size) {
       // Implementation
   }
   ```

3. **Register Handler**: Map opcode to handler in `CommandManager`
   ```c
   CommandManager_RegisterHandler(CMD_NEW_FEATURE, NewFeature_Execute);
   ```

4. **Write Unit Test**: Add test in `Tests/test_unit/test/test_new_feature.c`
   ```c
   void test_NewFeature_Execute(void) {
       // Test implementation
   }
   ```

5. **Update Documentation**: Document opcode in `docs/architecture/protocol.md`

### Modifying Peripherals with STM32CubeMX

1. Open `patgen_stm32.ioc` in STM32CubeMX
2. Configure peripheral (clock, pins, DMA, interrupts)
3. Generate code (preserves `/* USER CODE BEGIN/END */` blocks)
4. Add initialization in `main.c` or relevant module
5. Update module interface if needed

### Running Unit Tests

```bash
cd Tests/test_unit
ceedling test:all          # Run all tests
ceedling test:module_name  # Run specific test
ceedling gcov:all          # Run with coverage
```

### Building Firmware

**Using STM32CubeIDE**:
1. Import project: `File → Import → Existing Projects into Workspace`
2. Select `patgen_stm32/` directory
3. Build: Click hammer icon or `Project → Build Project`
4. Flash: `Run → Debug As → STM32 MCU Application`

### Pre-commit Hooks

Before committing:
1. Hooks run automatically (if installed via `pre-commit install`)
2. Clang-format applied to `Modules/`, `Utils/`, `Tests/`
3. STM32 generated files excluded (`Core/`, `Drivers/`, `.ioc`)

## Testing Strategy

### Unit Testing Scope

**Tested** (with Ceedling/Unity/CMock):
- Communication module
- Command Manager
- Flashing module
- Monitoring module
- Memory module
- File Manager (JSON)

**Not Unit Tested** (validated via integration tests):
- HAL drivers (ST-provided)
- Low-level peripherals (UART, SPI, I2C, CAN, GPIO)
- Hardware-dependent code

### Test Philosophy

- **Mock hardware dependencies** using CMock
- **Test business logic** independent of hardware
- **Integration tests on target** for hardware validation
- **Maintain high coverage** (>80%) for tested modules

## References

- [ONBOARDING.md](ONBOARDING.md) - New developer onboarding
- [CONTRIBUTORS.md](CONTRIBUTORS.md) - Team roster
- [STM32H753ZI Datasheet](https://www.st.com/resource/en/datasheet/stm32h753zi.pdf)
- [STM32H753ZI Reference Manual](https://www.st.com/resource/en/reference_manual/dm00176879.pdf)
