# Command Manager Module

## Overview

The Command Manager is the central orchestration module that interprets commands received from the PC, validates them, and dispatches execution to the appropriate hardware or functional module. It serves as the application logic hub.

### Purpose and Role

- Centralizes command interpretation and validation
- Routes commands to appropriate modules (UART, I2C, SPI, CAN, GPIO, etc.)
- Structures and returns responses to the Communication module
- Ensures argument coherence and parameter validation

### Key Capabilities

- Opcode-to-function dispatch table
- Command validation and error checking
- Multi-module coordination
- Response formatting with ACK/NACK status
- FreeRTOS queue-based command processing

## Features

### Command Dispatch

The module uses a dispatch table to map opcodes to handler functions:

```c
typedef struct {
    uint8_t opcode;                  // Command opcode
    PFCmdCallback_t func;            // Handler function pointer
} STCmdDispatchEntry_t;
```

### Response Format

Every response includes a status byte:

- **0x00 (CMD_STATUS_ACK)**: Success
- **0xFF (CMD_STATUS_NACK)**: Failure
- Other values: Module-specific error codes

### Command Flow

1. **Reception**: Command received from Communication module
2. **Validation**: Check opcode and payload consistency
3. **Dispatch**: Call appropriate module handler
4. **Response**: Format result and return to Communication

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- initCommandManager(), executeCommand()
+---------------------------+
| Dispatch Table            |  <- Opcode → Handler mapping
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS queues for command flow, mutex protection
+---------------------------+
| Module Interfaces         |  <- UART, I2C, SPI, CAN, GPIO, Flash, JSON, Monitoring
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    Comm[Communication] --> CmdMgr[Command Manager]
    CmdMgr --> HW[Hardware Modules]
    CmdMgr --> Monitor[Monitoring]
    HW --> Monitor
```

### Dispatch Table Example

```c
STCmdDispatchEntry_t CMD_Table[] = {
    {0x01, handle_write_uart},     // WRITE_UART
    {0x02, handle_read_uart},      // READ_UART
    {0x03, handle_write_i2c},      // WRITE_I2C
    {0x04, handle_read_i2c},       // READ_I2C
    {0x05, handle_write_spi},      // WRITE_SPI
    {0x06, handle_read_spi},       // READ_SPI
    {0x07, handle_write_can},      // WRITE_CAN
    {0x08, handle_read_can},       // READ_CAN
    {0x09, handle_config_gpio},    // CONFIG_GPIO
    {0x0A, handle_read_gpio},      // READ_GPIO
    {0x0B, handle_apply_ioconf},   // APPLY_IOCONF
    {0x0C, handle_flash_init},     // CMD_FLASH_INIT
    {0x0D, handle_flash_segment},  // CMD_FLASH_SEGMENT
    {0x0E, handle_flash_end},      // CMD_FLASH_END
    {0x0F, handle_monitor_reset},  // CMD_MONITOR_RESET
    {0x10, handle_monitor_send},   // CMD_MONITOR_SEND
    {0x11, handle_memory_read_seq},// CMD_MEMORY_READ_SEQ
    {0x12, handle_memory_read_resp}// CMD_MEMORY_READ_RESP
};
```

### FreeRTOS Integration

- **Task**: `Task_CMD`
- **Queues**:
    - `Queue_CMD_RX`: Commands from Communication module
    - `Queue_CMD_TX`: Responses to Communication module
- **Synchronization**:
    - **Mutex**: Protects access to hardware modules

## API Reference

### Initialization

#### `ENCmdError_t initCommandManager(void)`

Initializes the Command Manager and prepares FreeRTOS resources.

**Processing:**

- Initializes dispatch table
- Creates queues and mutexes
- Prepares module interfaces

**Returns:**

- `0x00`: Success

---

### Execute Command

#### `STCommResponse_t executeCommand(const STCommCommand_t* pstCmd)`

Executes a command by dispatching to the appropriate module.

**Parameters:**

- `pstCmd`: Command structure (opcode + payload)

**Processing:**

1. Validate opcode (check if in dispatch table)
2. Verify payload size matches expected length
3. Call handler function from dispatch table
4. Format response with status (ACK/NACK)
5. Return response structure

**Returns:**

- `STCommResponse_t`: Response structure with status and data

---

### Handler Function Prototype

#### `STCommResponse_t handle_<command>(STCommCommand_t* pstCmd)`

Template for command handler functions.

**Example:**

```c
STCommResponse_t handle_write_uart(STCommCommand_t* pstCmd) {
    STCommResponse_t resp = {0};
    resp.ui8Opcode = pstCmd->ui8Opcode;
    resp.ui16PayloadLength = 1;

    // Call UART module
    ENUartError_t result = writeUart(1, pstCmd->payload, pstCmd->ui16PayloadLength, 100);

    if (result == 0x00) {
        resp.payload[0] = CMD_STATUS_ACK;
    } else {
        resp.payload[0] = CMD_STATUS_NACK;
    }

    return resp;
}
```

## Configuration

### Command Structure

```c
typedef struct __attribute__((packed)) {
    uint8_t ui8Opcode;
    uint16_t ui16PayloadLength;
    uint8_t payload[MAX_PAYLOAD];
} STCommCommand_t;
```

### Response Structure

```c
typedef struct __attribute__((packed)) {
    uint8_t ui8Opcode;
    uint16_t ui16PayloadLength;
    uint8_t payload[MAX_PAYLOAD];
} STCommResponse_t;
```

## Usage Examples

### Example 1: Simple Command Execution

```c
STCommCommand_t cmd = {
    .ui8Opcode = 0x01,              // WRITE_UART
    .ui16PayloadLength = 4,
    .payload = {0xAA, 0xBB, 0xCC, 0xDD}
};

STCommResponse_t resp = executeCommand(&cmd);

if (resp.payload[0] == CMD_STATUS_ACK) {
    printf("Command executed successfully\n");
} else {
    printf("Command failed\n");
}
```

### Example 2: Adding New Command

To add a new command (e.g., `0x20` for ADC read):

1. **Define handler function:**

```c
STCommResponse_t handle_read_adc(STCommCommand_t* pstCmd) {
    STCommResponse_t resp = {0};
    resp.ui8Opcode = pstCmd->ui8Opcode;

    // Read ADC value
    uint16_t adc_value = read_adc_channel(pstCmd->payload[0]);

    resp.ui16PayloadLength = 3;
    resp.payload[0] = CMD_STATUS_ACK;
    resp.payload[1] = (adc_value >> 8) & 0xFF;  // MSB
    resp.payload[2] = adc_value & 0xFF;         // LSB

    return resp;
}
```

2. **Add to dispatch table:**

```c
{0x20, handle_read_adc},  // READ_ADC
```

## Error Handling

### Error Codes

| Code (Hex) | Name                 | Description                     |
|------------|----------------------|---------------------------------|
| 0x00       | ERR_CMD_NONE         | Success                         |
| 0x01       | ERR_CMD_INVALID      | Invalid opcode or payload       |
| 0x02       | ERR_CMD_BUSY         | Resource busy                   |
| 0x03       | ERR_CMD_UNKNOWN      | Unsupported command             |
| 0x04       | ERR_CMD_HW_FAILURE   | Hardware module failure         |

### Error Handling Strategy

**Invalid Opcode (0x01):**

- Return NACK response
- Log error to Monitoring module
- Notify PC with error code

**Hardware Failure (0x04):**

- Propagate module-specific error code
- Return NACK with additional error info
- Log detailed diagnostic

**Busy (0x02):**

- Retry mechanism (optional)
- Return NACK to PC for manual retry

## Testing

### Unit Test Strategy

- Dispatch table tests
- Command validation tests
- Handler execution tests
- Error condition tests
- Response formatting tests

### Mock Requirements

- All hardware module functions (UART, I2C, SPI, CAN, GPIO)
- Monitoring module functions
- FreeRTOS queue functions

### Sample Test Cases

**Test file location:** `Tests/test_unit/test/test_command_manager.c`

```c
#include "unity.h"
#include "command_manager.h"
#include "mock_uart.h"

void test_execute_write_uart_success(void) {
    STCommCommand_t cmd = {
        .ui8Opcode = 0x01,
        .ui16PayloadLength = 2,
        .payload = {0xAA, 0xBB}
    };

    // Expect UART write call
    writeUart_ExpectAndReturn(1, cmd.payload, 2, 100, 0x00);

    STCommResponse_t resp = executeCommand(&cmd);

    TEST_ASSERT_EQUAL(0x01, resp.ui8Opcode);
    TEST_ASSERT_EQUAL(CMD_STATUS_ACK, resp.payload[0]);
}

void test_execute_invalid_opcode(void) {
    STCommCommand_t cmd = {
        .ui8Opcode = 0xFF,  // Invalid
        .ui16PayloadLength = 0
    };

    STCommResponse_t resp = executeCommand(&cmd);

    TEST_ASSERT_EQUAL(CMD_STATUS_NACK, resp.payload[0]);
}
```

## References

### Related Modules

- **[Communication Module](communication.md)**: Provides validated commands
- **[All Hardware Modules](uart.md)**: Executed by Command Manager
- **[Monitoring Module](monitoring.md)**: Receives execution logs
- **[JSON Module](json.md)**: Injects commands from JSON sequences

### Internal Documentation

- [ARCHITECTURE.md](../ARCHITECTURE.md): System architecture
- [Development Guide: Adding Commands](../development/commands.md)
- [Communication Protocol](../architecture/protocol.md): Opcode reference

### Opcode Table

Complete opcode table with corresponding modules:

| Opcode | Command              | Module            |
|--------|----------------------|-------------------|
| 0x01   | WRITE_UART           | UART              |
| 0x02   | READ_UART            | UART              |
| 0x03   | WRITE_I2C            | I2C               |
| 0x04   | READ_I2C             | I2C               |
| 0x05   | WRITE_SPI            | SPI               |
| 0x06   | READ_SPI             | SPI               |
| 0x07   | WRITE_CAN            | CAN               |
| 0x08   | READ_CAN             | CAN               |
| 0x09   | CONFIG_GPIO          | GPIO              |
| 0x0A   | READ_GPIO            | GPIO              |
| 0x0B   | APPLY_IOCONF         | IOCONF            |
| 0x0C   | CMD_FLASH_INIT       | Flashing          |
| 0x0D   | CMD_FLASH_SEGMENT    | Flashing          |
| 0x0E   | CMD_FLASH_END        | Flashing          |
| 0x0F   | CMD_MONITOR_RESET    | Monitoring        |
| 0x10   | CMD_MONITOR_SEND     | Monitoring        |
| 0x11   | CMD_MEMORY_READ_SEQ  | Memory            |
| 0x12   | CMD_MEMORY_READ_RESP | Memory            |
