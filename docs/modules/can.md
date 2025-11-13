# CAN Module

## Overview

The CAN (Controller Area Network) module enables robust message exchange on a CAN bus with the STM32H753ZI FDCAN peripherals. This module is essential for automotive and industrial applications requiring reliable, prioritized communication.

### Purpose and Role

- Provides CAN bus communication for the PATGEN test platform
- Supports standard and extended CAN identifiers
- Enables hardware filtering for selective message reception
- Manages bus arbitration and error detection

### Key Capabilities

- Multiple CAN instances (FDCAN1, FDCAN2)
- Standard (11-bit) and Extended (29-bit) identifiers
- Hardware message filtering
- CAN FD (Flexible Data-rate) support
- Multiple operating modes: Normal, Loopback, Silent

## Features

### CAN Modes

| Mode     | Description                                     |
|----------|-------------------------------------------------|
| Normal   | Standard operation on CAN bus                   |
| Loopback | Internal test mode without bus transmission     |
| Silent   | Passive bus monitoring without transmission     |

### Bitrate Range

- **Minimum**: 10 kbps
- **Maximum**: 1 Mbps (classic CAN)
- **CAN FD**: Up to 5 Mbps data phase (if enabled)

### Message Format

- **Standard ID**: 11-bit identifier
- **Extended ID**: 29-bit identifier
- **Data Length**: 0-8 bytes (classic CAN), 0-64 bytes (CAN FD)
- **Priority**: Lower ID = higher priority

### Hardware Filtering

- Filter by exact ID
- Filter by ID mask (range)
- Filter by group
- Priority-based filtering via FIFO configuration

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- initCan(), sendCan(), receiveCan()
+---------------------------+
| Service Layer             |  <- Message formatting, filtering, error handling
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS queues, semaphores for message handling
+---------------------------+
| HAL Driver Layer          |  <- STM32 HAL FDCAN functions
+---------------------------+
| Hardware (FDCAN)          |
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    PC[PC] <--> Comm[Communication]
    Comm --> CmdMgr[Command Manager]
    CmdMgr --> CAN[CAN Module]
    CAN --> Bus[CAN Bus]
    CAN --> Monitor[Monitoring Module]
    Monitor --> Comm
```

### FreeRTOS Integration

- **Task**: `Task_CAN`
- **Queues**:
    - `Queue_CAN_RX`: Reception FIFO
    - `Queue_CAN_TX`: Transmission queue
- **Synchronization**:
    - **Semaphore**: Signals message reception
    - **Mutex**: Protects bus access

## API Reference

### Initialization

#### `ENCanError_t initCan(const STCanConfig_t* pstConfig)`

**Configuration Structure:**

```c
typedef struct {
    uint8_t ui8Instance;      // 1 = FDCAN1, 2 = FDCAN2
    uint32_t ui32Bitrate;     // 10 kbps to 1 Mbps
    uint8_t ui8IdType;        // 0=Standard (11-bit), 1=Extended (29-bit)
    uint8_t ui8Mode;          // 0=Normal, 1=Loopback, 2=Silent
    uint8_t ui8FdEnable;      // 0=Classic CAN, 1=CAN FD
    uint32_t ui32TimeoutMs;   // Timeout: 1-5000 ms
} STCanConfig_t;
```

**Returns:**

- `0x00`: Success
- `0x11`: Invalid parameter

---

### Send Message

#### `ENCanError_t sendCan(uint8_t ui8Instance, uint32_t ui32Id, const uint8_t* pui8Data, uint8_t ui8Len, uint8_t ui8IdType, uint32_t ui32TimeoutMs)`

**Parameters:**

- `ui8Instance`: CAN instance (1 or 2)
- `ui32Id`: Message identifier
- `pui8Data`: Data buffer
- `ui8Len`: Data length (max 8 bytes for classic CAN)
- `ui8IdType`: 0=Standard, 1=Extended
- `ui32TimeoutMs`: Timeout

**Returns:**

- `0x00`: Success
- `0x10`: Timeout
- `0x16`: ACK error

---

### Receive Message

#### `ENCanError_t receiveCan(uint8_t ui8Instance, uint32_t* pui32Id, uint8_t* pui8Data, uint8_t* pui8Len, uint8_t* pui8IdType, uint32_t ui32TimeoutMs)`

**Parameters:**

- `ui8Instance`: CAN instance
- `pui32Id`: Received message ID
- `pui8Data`: Data buffer
- `pui8Len`: Data length
- `pui8IdType`: ID type
- `ui32TimeoutMs`: Timeout

**Returns:**

- `0x00`: Success
- `0x10`: Timeout

## Configuration

### Pin Mappings

| CAN Instance | RX Pin | TX Pin |
|--------------|--------|--------|
| FDCAN1       | PD0    | PD1    |
| FDCAN2       | PB5    | PB6    |

### Configuration Examples

**Standard CAN, 500 kbps:**

```c
STCanConfig_t config = {
    .ui8Instance = 1,
    .ui32Bitrate = 500000,    // 500 kbps
    .ui8IdType = 0,           // Standard 11-bit
    .ui8Mode = 0,             // Normal mode
    .ui8FdEnable = 0,         // Classic CAN
    .ui32TimeoutMs = 100
};
initCan(&config);
```

## Usage Examples

### Example 1: Send CAN Message

```c
uint32_t msg_id = 0x123;
uint8_t data[] = {0xAA, 0xBB, 0xCC, 0xDD};

ENCanError_t result = sendCan(1, msg_id, data, 4, 0, 100);

if (result != 0x00) {
    // Handle error
}
```

### Example 2: Receive CAN Message

```c
uint32_t msg_id;
uint8_t data[8];
uint8_t len;
uint8_t id_type;

ENCanError_t result = receiveCan(1, &msg_id, data, &len, &id_type, 500);

if (result == 0x00) {
    printf("Received ID: 0x%X, Len: %d\n", msg_id, len);
}
```

## Error Handling

### Error Codes

| Code (Hex) | Name                 | Detection  | Description              |
|------------|----------------------|------------|--------------------------|
| 0x00       | ERR_NONE             | -          | Success                  |
| 0x10       | ERR_CAN_TIMEOUT      | Timer      | Timeout                  |
| 0x11       | ERR_CAN_INVALID_PARAM| SW check   | Invalid parameter        |
| 0x12       | ERR_CAN_BIT_ERROR    | CAN flag   | Bit error                |
| 0x13       | ERR_CAN_STUFF_ERROR  | CAN flag   | Bit stuffing error       |
| 0x14       | ERR_CAN_CRC_ERROR    | CAN flag   | CRC error                |
| 0x15       | ERR_CAN_FORM_ERROR   | CAN flag   | Format error             |
| 0x16       | ERR_CAN_ACK_ERROR    | CAN flag   | No acknowledgment        |

## Testing

### Unit Test Strategy

- Initialization tests
- Message transmission tests
- Message reception tests
- Error condition tests
- Loopback mode tests

### Mock Requirements

- `HAL_FDCAN_*` functions (HAL FDCAN drivers)
- `HAL_GPIO_*` functions
- `HAL_RCC_*` functions
- FreeRTOS functions (xQueueSend, xQueueReceive, osSemaphoreAcquire, etc.)

## References

### Related Modules

- **[Communication Module](communication.md)**: Receives CAN commands
- **[Command Manager](command_manager.md)**: Dispatches opcodes 0x07, 0x08
- **[Monitoring Module](monitoring.md)**: Logs CAN events

### Opcodes

| Opcode | Command    | Description       |
|--------|------------|-------------------|
| 0x07   | WRITE_CAN  | Send CAN message  |
| 0x08   | READ_CAN   | Receive CAN message|
