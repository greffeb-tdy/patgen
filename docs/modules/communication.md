# Communication Module

## Overview

The Communication module establishes reliable USB CDC communication between the PC and the STM32H753ZI. This module is the primary interface for all command and response exchanges using a structured frame protocol.

### Purpose and Role

- Provides USB CDC interface for PC-STM32 communication
- Implements frame-based protocol with integrity verification
- Manages bidirectional data flow (commands and responses)
- Ensures data integrity using CRC-16-CCITT

### Key Capabilities

- USB CDC (Virtual COM port) communication
- Structured frame format with header, opcode, payload, CRC
- Frame validation and integrity checking
- Bidirectional communication (PC ↔ STM32)
- FreeRTOS integration for asynchronous operation

## Features

### Communication Protocol

The module uses a standardized frame format for all exchanges:

| Field          | Size     | Description                                      |
|----------------|----------|--------------------------------------------------|
| Header         | 1 byte   | 0xCC (PC→STM32) or 0xDD (STM32→PC)              |
| Opcode         | 1 byte   | Command identifier                               |
| Payload Size   | 2 bytes  | Length of payload (little-endian)                |
| Payload        | N bytes  | Command-specific data                            |
| CRC            | 2 bytes  | CRC-16-CCITT for integrity verification          |

### Frame Direction

- **0xCC**: PC → STM32 (command)
- **0xDD**: STM32 → PC (response)

### CRC-16-CCITT

- **Polynomial**: 0x1021
- **Initial value**: 0xFFFF
- **Covers**: Header + Opcode + Payload Size + Payload

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- initComm(), sendComm(), receiveCommCallback()
+---------------------------+
| Service Layer             |  <- Frame parsing, CRC validation, buffer management
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS queues for RX/TX, interrupt protection
+---------------------------+
| HAL Driver Layer          |  <- STM32 HAL USB (via Middleware)
+---------------------------+
| USB CDC Middleware        |  <- ST USB Device Library
+---------------------------+
| Hardware (USB)            |
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    PC[PC] <--> Comm[Communication Module]
    Comm <--> CmdMgr[Command Manager]
    Monitor[Monitoring Module] --> Comm
```

### Data Flow

**Reception (PC → STM32):**

1. USB interrupt receives bytes
2. `receiveCommCallback()` accumulates data in buffer
3. Complete frame detected → placed in `Queue_COM_RX`
4. `Task_COM` reads queue and calls `checkCommFrame()`
5. Valid frame → forwarded to Command Manager

**Transmission (STM32 → PC):**

1. Response prepared by Command Manager
2. `prepareCommResponseBuffer()` constructs frame
3. Frame placed in `Queue_COM_TX`
4. `sendComm()` transmits via USB CDC

### FreeRTOS Integration

- **Task**: `Task_COM`
- **Queues**:
    - `Queue_COM_RX`: Received frames from PC
    - `Queue_COM_TX`: Responses to transmit
- **Synchronization**:
    - USB interrupt-driven reception
    - Asynchronous transmission

## API Reference

### Initialization

#### `ENCommError_t initComm(const STCommConfig_t* pstConfig)`

Initializes USB CDC and communication buffers.

**Configuration Structure:**

```c
typedef struct {
    uint16_t ui16MaxPayloadSize;  // e.g., 256 or 512 bytes
    uint32_t ui32TimeoutMs;        // Reception timeout: 1-5000 ms
    uint8_t ui8EnableCrc;          // 1=enabled, 0=disabled
} STCommConfig_t;
```

**Processing:**

- Calls `MX_USB_DEVICE_Init()` (ST library)
- Configures RX/TX buffers
- Sets up USB reception callback

**Returns:**

- `0x00`: Success

---

### Send Frame

#### `ENCommError_t sendComm(const uint8_t* pui8Buffer, uint16_t ui16Length, uint32_t ui32TimeoutMs)`

Transmits a frame to the PC via USB CDC.

**Parameters:**

- `pui8Buffer`: Frame buffer (complete packet)
- `ui16Length`: Frame size
- `ui32TimeoutMs`: Transmission timeout

**Returns:**

- `0x00`: Success
- `0x01`: Timeout
- `0x0D`: Busy

---

### Reception Callback

#### `void receiveCommCallback(const uint8_t* pui8Buffer, uint16_t ui16Length)`

Called by USB interrupt when data is received.

**Processing:**

- Accumulates bytes in internal buffer
- Detects complete frame
- Sends frame to `Queue_COM_RX`

---

### Frame Validation

#### `ENCommError_t checkCommFrame(const uint8_t* pui8Buffer, uint16_t ui16Length, STCommPacket_t* pstPacket)`

Validates frame integrity and extracts data.

**Processing:**

1. Verify minimum frame size
2. Check header (0xCC or 0xDD)
3. Verify payload size consistency
4. Validate opcode
5. Compute and compare CRC
6. Copy to packet structure if valid

**Returns:**

- `0x00`: Valid frame
- `0x02`: Invalid header
- `0x03`: Invalid payload size
- `0x04`: Unknown command
- `0x06`: CRC mismatch

---

### CRC Calculation

#### `uint16_t computeCommCrc(const uint8_t* pui8Data, uint16_t ui16Length)`

Computes CRC-16-CCITT for frame verification.

**Parameters:**

- `pui8Data`: Data buffer
- `ui16Length`: Data size

**Returns:**

- CRC value

---

### Prepare Response

#### `void prepareCommResponseBuffer(const STCommResponse_t* pstResponse, uint8_t* pui8OutFrame, uint16_t ui16Length)`

Constructs a complete response frame ready for transmission.

**Parameters:**

- `pstResponse`: Response structure (opcode + payload)
- `pui8OutFrame`: Output buffer
- `ui16Length`: Payload length

**Processing:**

- Adds header (0xDD)
- Inserts opcode and payload size
- Copies payload
- Computes and appends CRC

## Configuration

### Packet Structures

**Command/Response Structure:**

```c
typedef struct __attribute__((packed)) {
    uint8_t ui8Opcode;
    uint16_t ui16PayloadLength;
    uint8_t payload[MAX_PAYLOAD];  // MAX_PAYLOAD = 512
} STCommCommandResponse_t;

typedef STCommCommandResponse_t STCommCommand_t;
typedef STCommCommandResponse_t STCommResponse_t;
```

**Packet Structure:**

```c
typedef struct __attribute__((packed)) {
    uint8_t ui8Header;  // 0xCC or 0xDD
    union {
        STCommCommand_t stCommand;
        STCommResponse_t stResponse;
    } stMsg;
} STCommPacket_t;
```

### Response Format

The first byte of the response payload indicates status:

- **0x00**: ACK (success)
- **0xFF**: NACK (failure)
- Other codes: Specific error codes

## Usage Examples

### Example 1: Send Response

```c
STCommResponse_t response = {
    .ui8Opcode = 0x01,           // WRITE_UART
    .ui16PayloadLength = 1,
    .payload = {0x00}            // ACK
};

uint8_t frame[520];  // Max frame size
prepareCommResponseBuffer(&response, frame, 1);

sendComm(frame, 6, 100);  // 1 header + 1 opcode + 2 size + 1 payload + 2 CRC
```

### Example 2: Validate Received Frame

```c
uint8_t rx_buffer[520];
uint16_t rx_length = 10;
STCommPacket_t packet;

ENCommError_t result = checkCommFrame(rx_buffer, rx_length, &packet);

if (result == 0x00) {
    // Valid frame, process command
    printf("Opcode: 0x%02X\n", packet.stMsg.stCommand.ui8Opcode);
} else if (result == 0x06) {
    printf("CRC error detected\n");
}
```

## Error Handling

### Error Codes

| Code (Hex) | Name                    | Description                  |
|------------|-------------------------|------------------------------|
| 0x00       | ERR_COMM_NONE           | Success                      |
| 0x01       | ERR_COMM_TIMEOUT        | Transmission timeout         |
| 0x02       | ERR_COMM_HEADER         | Invalid header               |
| 0x03       | ERR_COMM_PAYLOAD_SIZE   | Payload size mismatch        |
| 0x04       | ERR_COMM_COMMAND        | Unknown opcode               |
| 0x05       | ERR_COMM_INVALID_PARAM  | Invalid parameter            |
| 0x06       | ERR_COMM_CRC            | CRC verification failed      |
| 0x0D       | ERR_COMM_BUSY           | Resource busy                |
| 0x0F       | ERR_COMM_UNKNOWN        | Unknown error                |

### Error Handling Strategy

**CRC Mismatch (0x06):**

- Discard frame
- Request retransmission from PC
- Log error to Monitoring module

**Invalid Header (0x02):**

- Discard bytes until valid header found
- Resynchronize frame detection

**Unknown Command (0x04):**

- Send NACK response to PC
- Log unsupported opcode

## Testing

### Unit Test Strategy

- Frame validation tests
- CRC calculation tests
- Callback processing tests
- Error condition tests

### Mock Requirements

- `USB_Device_*` functions (ST USB library)
- DMA transfer functions

## References

### Related Modules

- **[Command Manager](command_manager.md)**: Receives validated commands
- **[Monitoring Module](monitoring.md)**: Logs communication events
- **All Hardware Modules**: Executed commands come through this module

### External Documentation

- [USB CDC Class Specification](https://www.usb.org/document-library/class-definitions-communication-devices-12)
- [I-CUBE-USBD-Composite Library](https://github.com/alambe94/I-CUBE-USBD-Composite)
