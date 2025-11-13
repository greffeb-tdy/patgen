# Flashing Module

## Overview

The Flashing module enables dynamic programming of external memory components or slave microcontrollers via streaming segmented transfers. This module avoids intensive RAM usage by processing data in chunks.

### Purpose and Role

- Programs external EEPROM, NOR Flash, or slave MCUs
- Receives binary data in segments from PC
- Transfers data via SPI, I2C, or UART to target component
- Verifies data integrity using CRC and checksum

### Key Capabilities

- Streaming segment-by-segment flashing (no full file in RAM)
- Multiple protocols: SPI, I2C, UART
- Configurable segment sizes: 64, 128, 256 bytes
- Multi-layer verification: checksum per segment, CRC per segment, global CRC
- Automatic retry on failure (configurable)

## Features

### Supported Protocols

| Protocol | Speed Range           | Use Case                        |
|----------|-----------------------|---------------------------------|
| SPI      | 100 kHz - 10 MHz      | Flash memories, fast devices    |
| I2C      | 10 kHz - 1 MHz        | EEPROM, slow memories           |
| UART     | 9600 - 115200 baud    | Slave MCU programming           |

### Segment Sizes

- **64 bytes**: Small transfers, low RAM usage
- **128 bytes**: Standard (default)
- **256 bytes**: Large transfers, faster flashing

### Integrity Verification

1. **Checksum per segment**: Quick verification before write
2. **CRC per segment**: Robust integrity check
3. **Global CRC**: Final verification after complete transfer

### Retry Mechanism

- **Default retries**: 3 attempts per segment
- **Configurable range**: 1 to 5 retries
- **Behavior**: NACK sent to PC, segment retransmitted

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- initFlashing(), writeFlashSegment(), endFlashingTransfer()
+---------------------------+
| Service Layer             |  <- Segment management, CRC verification, retry logic
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS semaphores, mutex for bus protection
+---------------------------+
| Protocol Layer            |  <- SPI/I2C/UART interface (via HAL)
+---------------------------+
| Target Component          |
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    PC[PC] <--> Comm[Communication]
    Comm --> CmdMgr[Command Manager]
    CmdMgr --> Flash[Flashing Module]
    Flash --> Protocol[SPI/I2C/UART]
    Flash --> Monitor[Monitoring Module]
    Monitor --> Comm
    Protocol --> Target[Target Component]
```

### Command Sequence

1. **CMD_FLASH_INIT**: Initialize flash parameters
2. **CMD_FLASH_SEGMENT** (x N): Send each segment
3. **CMD_FLASH_END**: Finalize and verify

### FreeRTOS Integration

- **Task**: `Task_FLASH`
- **Queues**:
    - `Queue_FLASH_RX`: Segment reception
    - `Queue_FLASH_TX`: ACK/NACK transmission
- **Synchronization**:
    - **Semaphore**: Signals write completion
    - **Mutex**: Protects protocol bus access

## API Reference

### Initialization

#### `ENFlashError_t initFlashing(const STFlashConfig_t* pstConfig)`

**Configuration Structure:**

```c
typedef struct {
    uint8_t ui8Protocol;         // 0=SPI, 1=I2C, 2=UART
    uint32_t ui32StartAddr;      // Start address (16 or 32-bit)
    uint16_t ui16SegmentSize;    // 64, 128, or 256 bytes
    uint32_t ui32TransferHz;     // Transfer speed (Hz or baud)
    uint8_t ui8ComponentType;    // 0=EEPROM, 1=NOR Flash, 2=MCU
    uint8_t ui8Retries;          // Max retries per segment
    uint8_t ui8CrcMode;          // 0=none, 1=per segment, 2=global
    uint32_t ui32TimeoutMs;      // Timeout per segment
} STFlashConfig_t;
```

**Returns:**

- `0x00`: Success
- `0x23`: Invalid parameter

---

### Write Segment

#### `ENFlashError_t writeFlashSegment(const uint8_t* pui8Data, uint16_t ui16Length)`

Writes a binary segment to target component.

**Parameters:**

- `pui8Data`: Segment data
- `ui16Length`: Segment size

**Returns:**

- `0x00`: Success
- `0x20`: Timeout
- `0x21`: CRC fail
- `0x22`: Write fail

---

### Finalize Transfer

#### `ENFlashError_t endFlashingTransfer(void)`

Completes the flash operation with optional global verification.

**Returns:**

- `0x00`: Success

---

### Compute CRC

#### `uint16_t computeFlashingCrc(const uint8_t* pui8Data, uint16_t ui16Length)`

Calculates CRC-16-CCITT for verification.

**Returns:**

- CRC value

## Configuration

### Configuration Examples

**Flash EEPROM via I2C:**

```c
STFlashConfig_t config = {
    .ui8Protocol = 1,              // I2C
    .ui32StartAddr = 0x0000,
    .ui16SegmentSize = 128,
    .ui32TransferHz = 400000,      // 400 kHz
    .ui8ComponentType = 0,         // EEPROM
    .ui8Retries = 3,
    .ui8CrcMode = 1,               // Per segment
    .ui32TimeoutMs = 100
};
initFlashing(&config);
```

**Flash NOR Flash via SPI:**

```c
STFlashConfig_t config = {
    .ui8Protocol = 0,              // SPI
    .ui32StartAddr = 0x00000000,
    .ui16SegmentSize = 256,
    .ui32TransferHz = 10000000,    // 10 MHz
    .ui8ComponentType = 1,         // NOR Flash
    .ui8Retries = 3,
    .ui8CrcMode = 2,               // Global CRC
    .ui32TimeoutMs = 50
};
initFlashing(&config);
```

## Usage Examples

### Example 1: Flash Segment

```c
uint8_t segment[128] = { /* binary data */ };

ENFlashError_t result = writeFlashSegment(segment, 128);

if (result == 0x00) {
    // ACK sent to PC
} else {
    // NACK sent, retry triggered
}
```

### Example 2: Complete Flash Sequence

```c
// Initialize
initFlashing(&config);

// Write all segments
for (int i = 0; i < total_segments; i++) {
    writeFlashSegment(segments[i], segment_size);
}

// Finalize
endFlashingTransfer();
```

## Error Handling

### Error Codes

| Code (Hex) | Name                    | Description                    |
|------------|-------------------------|--------------------------------|
| 0x00       | ERR_FLASH_NONE          | Success                        |
| 0x20       | ERR_FLASH_TIMEOUT       | Segment timeout                |
| 0x21       | ERR_FLASH_CRC_FAIL      | CRC verification failed        |
| 0x22       | ERR_FLASH_WRITE_FAIL    | Write operation failed         |
| 0x23       | ERR_FLASH_INVALID_PARAM | Invalid configuration          |
| 0x24       | ERR_FLASH_SEGMENT_SIZE  | Invalid segment size           |

### Retry Policy

- **On CRC failure**: Reject segment, send NACK, wait for retransmission
- **On write failure**: Retry up to configured count
- **On timeout**: Trigger retry if allowed
- **After max retries**: Stop process, send critical error to PC

## Testing

### Unit Test Strategy

- Initialization tests
- Segment write tests
- CRC verification tests
- Retry mechanism tests
- Timeout handling tests

### Mock Requirements

- `SPI/I2C/UART` module functions
- CRC calculation functions

## References

### Related Modules

- **[Communication Module](communication.md)**: Receives flash commands
- **[Command Manager](command_manager.md)**: Dispatches opcodes 0x0C, 0x0D, 0x0E
- **[SPI/I2C/UART Modules](spi.md)**: Transfer protocols
- **[Monitoring Module](monitoring.md)**: Logs flash progress

### Opcodes

| Opcode | Command            | Description                  |
|--------|--------------------|------------------------------|
| 0x0C   | CMD_FLASH_INIT     | Initialize flash operation   |
| 0x0D   | CMD_FLASH_SEGMENT  | Send flash segment           |
| 0x0E   | CMD_FLASH_END      | Finalize flash operation     |
