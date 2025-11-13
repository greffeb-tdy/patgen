# Architecture Overview

This page provides a high-level overview of the PATGEN architecture. For complete details, see [ARCHITECTURE.md](../ARCHITECTURE.md).

## System Architecture

PATGEN consists of two main components:

```mermaid
graph LR
    subgraph Host["Host PC"]
        CLI["CLI / GUI<br/>Interface"]
        PATTERN["Pattern<br/>Generator"]
    end

    subgraph STM32["STM32 Board"]
        CMD["Command Mgr"]
        MOD["Modules<br/>UART/SPI<br/>I2C/CAN<br/>GPIO"]
    end

    CLI -.->|"USB CDC Serial<br/>Custom Protocol<br/>(Header + CRC)"| CMD
    PATTERN -.->|"USB CDC Serial<br/>Custom Protocol<br/>(Header + CRC)"| CMD
    CMD --> MOD
```

## Key Design Principles

### 1. Modularity

Each peripheral and functional block is implemented as an independent module with:
- Clear interface (public API)
- Minimal dependencies
- Testable in isolation

### 2. Protocol-Based Communication

All PC-STM32 communication follows a structured protocol:
- **Framing**: Header, Opcode, Size, Payload, CRC
- **Error Detection**: CRC-16-CCITT
- **Bidirectional**: PC sends commands, STM32 responds

### 3. Command-Driven Architecture

The STM32 is passive, executing commands sent by the PC:
1. PC sends command frame
2. STM32 parses and validates
3. Command Manager dispatches to appropriate module
4. Module executes and returns result
5. STM32 sends response frame

### 4. Layered Design

```
Application Layer     [Command Manager] [Flashing] [Monitoring]
                              │
Communication Layer    [USB CDC] [Frame Parser] [CRC]
                              │
Hardware Modules      [UART] [I2C] [SPI] [CAN] [GPIO]
                              │
HAL/BSP Layer         [STM32 HAL Drivers]
                              │
Hardware              [STM32H753ZI Peripherals]
```

## Core Components

### Communication Module

**Purpose**: Manage USB CDC interface and protocol handling

**Responsibilities**:
- Receive frames from USB CDC
- Parse frame structure
- Validate CRC
- Pass commands to Command Manager
- Send response frames

**Location**: `Modules/Communication/`

---

### Command Manager

**Purpose**: Central command dispatcher

**Responsibilities**:
- Maintain opcode-to-handler mapping
- Validate commands
- Route to appropriate module
- Handle errors gracefully

**Location**: `Modules/CommandManager/`

**Example Opcodes**:
- `0x10`: UART Write
- `0x11`: UART Read
- `0x20`: I2C Write
- `0x21`: I2C Read
- `0x30`: SPI Transfer
- `0x40`: CAN Send

---

### Hardware Modules

Each peripheral has a dedicated module:

| Module | Purpose | Location | Documentation |
|--------|---------|----------|---------------|
| UART | Serial communication | `Modules/UART/` | [Detailed Docs](../modules/uart.md) |
| I2C | I2C master interface | `Modules/I2C/` | [Detailed Docs](../modules/i2c.md) |
| SPI | SPI master/slave | `Modules/SPI/` | [Detailed Docs](../modules/spi.md) |
| CAN | CAN bus communication | `Modules/CAN/` | [Detailed Docs](../modules/can.md) |
| GPIO | Digital I/O control | `Modules/GPIO/` | [Detailed Docs](../modules/gpio.md) |

**Application Modules:**

| Module | Purpose | Documentation |
|--------|---------|---------------|
| Communication | USB CDC interface | [Detailed Docs](../modules/communication.md) |
| Command Manager | Command dispatcher | [Detailed Docs](../modules/command_manager.md) |
| JSON | JSON file parsing | [Detailed Docs](../modules/json.md) |
| Memory | RAM/Flash management | `Modules/Memory/` | [Detailed Docs](../modules/memory.md) |
| Flashing | Program external memory | `Modules/Flashing/` | [Detailed Docs](../modules/flashing.md) |
| Monitoring | System logging | `Modules/Monitoring/` | [Detailed Docs](../modules/monitoring.md) |

!!! tip "Detailed Module Documentation"
    For comprehensive API references, configuration examples, error handling strategies, and testing guides for each module, visit the [Modules section](../modules/uart.md) in the navigation menu.

---

## Data Flow Example

**Scenario**: PC wants to send "Hello" via UART

```mermaid
sequenceDiagram
    participant PC
    participant USB as USB CDC
    participant COMM as Communication Module
    participant CMD as Command Manager
    participant UART as UART Module
    participant HAL as HAL Driver

    Note over PC: Create frame<br/>0xCC|0x10|0x05 0x00|Hello|CRC
    PC->>USB: Transmit frame
    USB->>COMM: Receive frame

    Note over COMM: Validate header (0xCC)<br/>Extract opcode (0x10)<br/>Extract payload ("Hello")<br/>Validate CRC

    COMM->>CMD: Dispatch command (0x10, "Hello")

    Note over CMD: Look up handler for 0x10<br/>Map to UART_Write

    CMD->>UART: UART_Write("Hello", 5)

    Note over UART: Configure UART peripheral<br/>Transmit bytes<br/>Wait for completion

    UART->>HAL: HAL_UART_Transmit()
    HAL-->>UART: Success
    UART-->>CMD: Return SUCCESS
    CMD-->>COMM: Status (0x00)

    Note over COMM: Build response frame<br/>0xDD|0x10|0x01 0x00|0x00|CRC

    COMM->>USB: Send response
    USB->>PC: Transmit response

    Note over PC: Verify CRC<br/>Check status
```

## Directory Structure

```
patgen_stm32/
├── Core/                  # System initialization
│   ├── Inc/
│   │   ├── main.h
│   │   ├── app_config.h   # Global configuration
│   │   └── stm32h7xx_hal_conf.h
│   └── Src/
│       ├── main.c         # Entry point
│       ├── system_stm32h7xx.c
│       └── stm32h7xx_it.c # Interrupt handlers
│
├── Modules/               # Functional modules (USER CODE)
│   ├── Communication/
│   ├── CommandManager/
│   ├── UART/
│   ├── I2C/
│   ├── SPI/
│   ├── CAN/
│   ├── GPIO/
│   ├── Memory/
│   ├── Flashing/
│   └── Monitoring/
│
├── Drivers/               # ST-provided (DO NOT MODIFY)
│   ├── STM32H7xx_HAL_Driver/
│   ├── CMSIS/
│   └── BSP/
│
├── Utils/                 # Utility functions
│   └── (CRC, logging, etc.)
│
└── Tests/                 # Unit tests
    └── test_unit/         # Ceedling tests
```

## Module Interface Design

Each module follows this pattern:

```c
// Module header (e.g., Modules/UART/Inc/uart.h)

// Initialization
void UART_Init(void);

// Configuration
void UART_Configure(uint32_t baudrate, UART_Parity parity);

// Operations
int UART_Transmit(uint8_t *data, uint16_t size);
int UART_Receive(uint8_t *buffer, uint16_t size);

// Status/Error handling
UART_Status UART_GetStatus(void);
```

**Benefits**:
- Clean, predictable interface
- Easy to mock for testing
- Self-documenting

## Error Handling Strategy

### Error Codes

Modules return standardized error codes:
```c
typedef enum {
    STATUS_OK = 0,
    ERROR_NULL_PTR = -1,
    ERROR_INVALID_PARAM = -2,
    ERROR_TIMEOUT = -3,
    ERROR_BUSY = -4,
    ERROR_NOT_INITIALIZED = -5,
} ModuleStatus;
```

### Error Propagation

1. Module function encounters error
2. Returns error code
3. Command Manager receives error
4. Communication sends error response to PC
5. PC interprets error and handles appropriately

### Logging

Errors are logged via Monitoring module:
```c
Monitoring_LogError("UART", "Transmission timeout");
```

PC can retrieve logs via dedicated command.

## Performance Considerations

### USB CDC Throughput

- Theoretical: Up to 12 Mbps (USB Full Speed)
- Practical: ~1 MB/s
- Latency: < 10ms per command

### Memory Usage

- Flash: ~256 KB (of 2 MB available)
- RAM: ~128 KB (of 1 MB available)
- Stack: 4 KB per task (using RTOS)

### Real-Time Constraints

- Command processing: < 100 ms
- UART/SPI/I2C: Timing dictated by peripheral config
- CAN: Real-time message handling

## Testing Strategy

### Unit Tests (Host PC)

Test high-level modules with mocked HAL:
- Communication module
- Command Manager
- Flashing module
- Monitoring module

**Tool**: Ceedling + Unity + CMock

**Target**: > 80% code coverage

### Integration Tests (Target Hardware)

Test hardware modules on actual board:
- UART loopback tests
- SPI with external device
- I2C with sensor
- CAN with CAN analyzer

### System Tests (PC + STM32)

End-to-end tests with real communication:
- Send commands from PC
- Verify responses
- Test error scenarios

## Development Workflow

1. **Define command**: Add opcode, document protocol
2. **Implement handler**: Create module function
3. **Write unit test**: Test with mocked HAL
4. **Integrate**: Register handler in Command Manager
5. **Test on hardware**: Validate with real peripherals
6. **Document**: Update protocol specification

## References

- **Complete Architecture**: [ARCHITECTURE.md](../ARCHITECTURE.md)
- **Communication Protocol**: [protocol.md](protocol.md)
- **Hardware Platform**: [hardware.md](hardware.md)
- **Adding Commands**: [development/commands.md](../development/commands.md)

---

For detailed information on any component, refer to the comprehensive [ARCHITECTURE.md](../ARCHITECTURE.md).
