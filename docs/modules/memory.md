# Memory Module

## Overview

The Memory module manages data storage for test sequences and command responses across RAM, internal Flash, and external NOR Flash. It provides persistent storage capabilities with configurable activation flags.

### Purpose and Role

- Provides persistent and temporary storage for test data
- Stores JSON test sequences for later execution
- Archives command responses for analysis
- Manages storage allocation across different memory types

### Key Capabilities

- Conditional storage via enable flags
- RAM storage for fast, temporary access
- Flash storage for persistent test sequences
- NOR Flash for response archiving
- Dynamic storage configuration

## Features

### Storage Types

| Storage Type | Purpose                  | Persistence | Speed    |
|--------------|--------------------------|-------------|----------|
| RAM          | Temporary response cache | Volatile    | Very Fast|
| Internal Flash| Test sequence storage   | Non-volatile| Medium   |
| NOR Flash    | Response archiving       | Non-volatile| Slow     |

### Storage Modes

- **Sequence Storage**: JSON test sequences (conditional via flag)
- **Response Storage**: Command execution results (conditional via flag)

### Configuration Flags

- `ui8EnableSequenceStorage`: Enable/disable sequence storage
- `ui8EnableResponseStorage`: Enable/disable response storage

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- storeMemorySequence(), storeMemoryResponse()
|                           |     readMemorySequence(), readMemoryResponse()
+---------------------------+
| Service Layer             |  <- Storage management, flag control
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS mutex for concurrent access protection
+---------------------------+
| HAL Driver Layer          |  <- STM32 HAL Flash functions
+---------------------------+
| Memory Driver             |  <- RAM, Flash, NOR Flash access
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    PC  <--> Comm[Communication module]
    Comm --> Memory[Memory Module]
    HW[Hardware Modules] --> Memory
    Memory --> Flash[Flash]
    Memory --> RAM[RAM / NOR Flash]
```

### FreeRTOS Integration

- **Task**: `Task_MEMORY`
- **Queue**: `Queue_MEMORY_CMD` for read/write requests
- **Synchronization**:
    - **Mutex**: Protects NOR Flash access
    - **Semaphore**: Signals read/write completion

## API Reference

### Store Sequence

#### `ENMemoryError_t storeMemorySequence(const uint8_t* pui8JsonData, uint16_t ui16Length)`

Stores a JSON test sequence in Flash (if enabled).

**Parameters:**

- `pui8JsonData`: JSON data pointer
- `ui16Length`: Data size

**Returns:**

- `0x00`: Success
- `0x40`: Invalid sequence
- `0x41`: Overflow

---

### Store Response

#### `ENMemoryError_t storeMemoryResponse(const STMemoryResponse_t* pstResponse)`

Stores a command response in RAM/NOR Flash (if enabled).

**Parameters:**

- `pstResponse`: Response structure

**Returns:**

- `0x00`: Success
- `0x42`: Buffer full

---

### Read Sequence

#### `ENMemoryError_t readMemorySequence(uint8_t* pui8Buffer, uint16_t* pui16Length)`

Reads stored JSON sequence from Flash.

**Parameters:**

- `pui8Buffer`: Reception buffer
- `pui16Length`: Data length

**Returns:**

- `0x00`: Success
- `0x43`: Sequence missing

---

### Read Response

#### `ENMemoryError_t readMemoryResponse(uint8_t ui8Index, STMemoryResponse_t* pstResponse)`

Reads a stored response by index.

**Parameters:**

- `ui8Index`: Response index
- `pstResponse`: Output structure

**Returns:**

- `0x00`: Success
- `0x44`: Invalid index

## Configuration

### Configuration Structure

```c
typedef struct {
    uint8_t ui8EnableSequenceStorage;   // 0=disabled, 1=enabled
    uint8_t ui8EnableResponseStorage;   // 0=disabled, 1=enabled
    uint16_t ui16MaxSequenceSize;        // Max sequence size (bytes)
    uint16_t ui16MaxResponseSize;        // Max response size (bytes)
} STMemoryConfig_t;
```

### Response Structure

```c
typedef struct {
    uint8_t ui8Opcode;
    uint16_t ui16PayloadLength;
    uint8_t payload[256];
    uint32_t ui32Timestamp;
} STMemoryResponse_t;
```

### Default Parameters

| Parameter           | Default Value | Range            |
|---------------------|---------------|------------------|
| max_sequence_size   | 1024 bytes    | 256-4096 bytes   |
| max_response_size   | 256 bytes     | 64-512 bytes     |
| num_responses       | 10            | 1-100            |

## Usage Examples

### Example 1: Store Test Sequence

```c
const char* json_seq = "[{\"opcode\":\"0x01\", \"payload\":\"AA BB\"}]";
uint16_t len = strlen(json_seq);

ENMemoryError_t result = storeMemorySequence((uint8_t*)json_seq, len);

if (result == 0x00) {
    printf("Sequence stored\n");
}
```

### Example 2: Store Response

```c
STMemoryResponse_t response = {
    .ui8Opcode = 0x01,
    .ui16PayloadLength = 2,
    .payload = {0xAA, 0xBB},
    .ui32Timestamp = HAL_GetTick()
};

storeMemoryResponse(&response);
```

### Example 3: Read Stored Response

```c
STMemoryResponse_t response;
ENMemoryError_t result = readMemoryResponse(0, &response);

if (result == 0x00) {
    printf("Opcode: 0x%02X, Len: %d\n",
           response.ui8Opcode, response.ui16PayloadLength);
}
```

## Error Handling

### Error Codes

| Code (Hex) | Name                        | Description                 |
|------------|-----------------------------|-----------------------------|
| 0x00       | ERR_MEMORY_NONE             | Success                     |
| 0x40       | ERR_MEMORY_INVALID_SEQUENCE | Invalid JSON format         |
| 0x41       | ERR_MEMORY_OVERFLOW         | Data too large              |
| 0x42       | ERR_MEMORY_BUFFER_FULL      | Storage full                |
| 0x43       | ERR_MEMORY_SEQUENCE_MISSING | No sequence found           |
| 0x44       | ERR_MEMORY_INVALID_INDEX    | Index out of range          |

## Testing

### Unit Test Strategy

- Storage/retrieval tests
- Flag-based enable/disable tests
- Overflow handling tests
- Index validation tests

### Mock Requirements

- Flash driver functions
- NOR Flash driver functions

## References

### Related Modules

- **[JSON Manager](json.md)**: Stores sequences
- **[Hardware Modules](uart.md)**: Store responses
- **[Communication Module](communication.md)**: Transmits stored data

### Opcodes

| Opcode | Command              | Description                |
|--------|----------------------|----------------------------|
| 0x11   | CMD_MEMORY_READ_SEQ  | Read stored sequence       |
| 0x12   | CMD_MEMORY_READ_RESP | Read stored response       |
