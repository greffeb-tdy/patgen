# Communication Protocol Specification

Complete USB CDC protocol specification for PC-STM32 communication.

## Protocol Overview

- **Transport**: USB CDC (Virtual COM Port)
- **Framing**: Custom binary protocol
- **Error Detection**: CRC-16-CCITT
- **Direction**: Bidirectional (Request/Response)
- **Byte Order**: Little-endian

## Frame Format

All frames follow this structure:

```mermaid
flowchart LR
    A["Header<br/>(1 byte)"]
    B["Opcode<br/>(1 byte)"]
    C["Payload Size<br/>(2 bytes)"]
    D["Payload<br/>(N bytes)"]
    E["CRC<br/>(2 bytes)"]

    A --> B --> C --> D --> E
```

### Field Descriptions

| Field | Size | Description | Values |
|-------|------|-------------|--------|
| Header | 1 byte | Frame start marker | `0xCC` (PC→STM32) or `0xDD` (STM32→PC) |
| Opcode | 1 byte | Command identifier | `0x00` - `0xFF` |
| Payload Size | 2 bytes | Payload length (little-endian) | `0x0000` - `0xFFFF` |
| Payload | N bytes | Command-specific data | Variable |
| CRC | 2 bytes | CRC-16-CCITT checksum | Computed over all preceding bytes |

## CRC Calculation

**Algorithm**: CRC-16-CCITT
- **Polynomial**: `0x1021`
- **Initial value**: `0xFFFF`
- **Input**: Header + Opcode + Payload Size + Payload
- **Output**: 2 bytes (little-endian)

**C Implementation**:
```c
uint16_t calculate_crc16(const uint8_t *data, uint16_t length) {
    uint16_t crc = 0xFFFF;
    for (uint16_t i = 0; i < length; i++) {
        crc ^= (uint16_t)data[i] << 8;
        for (uint8_t j = 0; j < 8; j++) {
            if (crc & 0x8000)
                crc = (crc << 1) ^ 0x1021;
            else
                crc <<= 1;
        }
    }
    return crc;
}
```

## Command Structure

### Request (PC → STM32)

```mermaid
flowchart LR
    A["Header<br/>0xCC"]
    B["Opcode"]
    C["Payload Size"]
    D["Payload"]
    E["CRC"]

    A --> B --> C --> D --> E
```

### Response (STM32 → PC)

```mermaid
flowchart LR
    A["Header<br/>0xDD"]
    B["Opcode"]
    C["Payload Size"]
    D["Payload"]
    E["CRC"]

    A --> B --> C --> D --> E
```

Response contains:
- **Same opcode** as request
- **Status byte** (first payload byte): `0x00` = success, non-zero = error
- **Additional data** (optional)

## Opcode Map

| Opcode | Command | Direction | Description |
|--------|---------|-----------|-------------|
| `0x10` | UART_WRITE | PC→STM32 | Transmit data via UART |
| `0x11` | UART_READ | PC→STM32 | Read data from UART |
| `0x12` | UART_CONFIG | PC→STM32 | Configure UART parameters |
| `0x20` | I2C_WRITE | PC→STM32 | I2C write transaction |
| `0x21` | I2C_READ | PC→STM32 | I2C read transaction |
| `0x22` | I2C_WRITE_READ | PC→STM32 | Combined I2C write-then-read |
| `0x30` | SPI_TRANSFER | PC→STM32 | SPI full-duplex transfer |
| `0x31` | SPI_CONFIG | PC→STM32 | Configure SPI parameters |
| `0x40` | CAN_SEND | PC→STM32 | Send CAN message |
| `0x41` | CAN_RECEIVE | PC→STM32 | Receive CAN message |
| `0x50` | GPIO_SET | PC→STM32 | Set GPIO pin high |
| `0x51` | GPIO_CLEAR | PC→STM32 | Set GPIO pin low |
| `0x52` | GPIO_READ | PC→STM32 | Read GPIO pin state |
| `0x60` | FLASH_ERASE | PC→STM32 | Erase flash memory |
| `0x61` | FLASH_WRITE | PC→STM32 | Write flash memory |
| `0x70` | SYS_RESET | PC→STM32 | Reset STM32 |
| `0x71` | SYS_STATUS | PC→STM32 | Get system status |

*(Add commands as needed)*

## Command Examples

### Example 1: UART Write

**Command**: Send "Hello" via UART

**Request**:
```
0xCC          // Header (PC to STM32)
0x10          // Opcode (UART_WRITE)
0x05 0x00     // Payload Size (5 bytes, little-endian)
0x48 0x65 0x6C 0x6C 0x6F  // Payload ("Hello")
0xXX 0xXX     // CRC
```

**Response**:
```
0xDD          // Header (STM32 to PC)
0x10          // Opcode (UART_WRITE)
0x01 0x00     // Payload Size (1 byte)
0x00          // Status (0x00 = success)
0xXX 0xXX     // CRC
```

### Example 2: I2C Read

**Command**: Read 4 bytes from I2C address 0x50

**Request**:
```
0xCC          // Header
0x21          // Opcode (I2C_READ)
0x02 0x00     // Payload Size (2 bytes)
0x50          // I2C Address
0x04          // Number of bytes to read
0xXX 0xXX     // CRC
```

**Response**:
```
0xDD          // Header
0x21          // Opcode (I2C_READ)
0x05 0x00     // Payload Size (5 bytes: status + 4 data bytes)
0x00          // Status (success)
0xAA 0xBB 0xCC 0xDD  // Read data
0xXX 0xXX     // CRC
```

### Example 3: GPIO Set

**Command**: Set GPIO pin 5 high

**Request**:
```
0xCC          // Header
0x50          // Opcode (GPIO_SET)
0x01 0x00     // Payload Size (1 byte)
0x05          // Pin number
0xXX 0xXX     // CRC
```

**Response**:
```
0xDD          // Header
0x50          // Opcode (GPIO_SET)
0x01 0x00     // Payload Size (1 byte)
0x00          // Status (success)
0xXX 0xXX     // CRC
```

## Error Codes

First byte of response payload indicates status:

| Code | Name | Description |
|------|------|-------------|
| `0x00` | SUCCESS | Command executed successfully |
| `0x01` | ERROR_INVALID_OPCODE | Unknown opcode |
| `0x02` | ERROR_INVALID_PAYLOAD | Invalid payload data |
| `0x03` | ERROR_CRC_MISMATCH | CRC validation failed |
| `0x04` | ERROR_TIMEOUT | Operation timed out |
| `0x05` | ERROR_BUSY | Peripheral busy |
| `0x06` | ERROR_NOT_INITIALIZED | Module not initialized |
| `0x07` | ERROR_HARDWARE | Hardware error |
| `0x08` | ERROR_BUFFER_FULL | Buffer overflow |

## Payload Formats

### UART Write (0x10)

**Request Payload**:
```
[Data byte 0] [Data byte 1] ... [Data byte N-1]
```

**Response Payload**:
```
[Status]
```

### I2C Write (0x20)

**Request Payload**:
```
[I2C Address] [Register] [Data byte 0] ... [Data byte N-1]
```

**Response Payload**:
```
[Status]
```

### SPI Transfer (0x30)

**Request Payload**:
```
[TX byte 0] [TX byte 1] ... [TX byte N-1]
```

**Response Payload**:
```
[Status] [RX byte 0] [RX byte 1] ... [RX byte N-1]
```

### GPIO Read (0x52)

**Request Payload**:
```
[Pin number]
```

**Response Payload**:
```
[Status] [Pin state: 0x00=low, 0x01=high]
```

## Implementation Guidelines

### PC-Side Implementation

```python
import serial

def send_command(port, opcode, payload):
    # Build frame
    header = 0xCC
    size = len(payload).to_bytes(2, 'little')
    frame = bytes([header, opcode]) + size + payload

    # Calculate CRC
    crc = calculate_crc16(frame)
    frame += crc.to_bytes(2, 'little')

    # Send
    port.write(frame)

    # Receive response
    response = port.read(6 + payload_size)  # Min 6 bytes + payload

    # Validate CRC
    if not validate_crc(response):
        raise CRCError()

    # Parse status
    status = response[4]
    if status != 0x00:
        raise CommandError(status)

    return response[5:-2]  # Return payload without status and CRC
```

### STM32-Side Implementation

```c
void process_frame(uint8_t *frame, uint16_t length) {
    // Validate header
    if (frame[0] != 0xCC) return;

    // Extract fields
    uint8_t opcode = frame[1];
    uint16_t payload_size = frame[2] | (frame[3] << 8);
    uint8_t *payload = &frame[4];
    uint16_t received_crc = frame[4 + payload_size] |
                            (frame[5 + payload_size] << 8);

    // Validate CRC
    uint16_t calculated_crc = calculate_crc16(frame, 4 + payload_size);
    if (calculated_crc != received_crc) {
        send_error_response(opcode, ERROR_CRC_MISMATCH);
        return;
    }

    // Dispatch command
    CommandManager_ProcessCommand(opcode, payload, payload_size);
}
```

## Best Practices

1. **Always validate CRC** before processing commands
2. **Check payload size** matches expected length
3. **Timeout responses** if no reply within 1 second
4. **Log protocol errors** for debugging
5. **Use sequence numbers** for commands requiring order (optional extension)

## References

- **Architecture**: [ARCHITECTURE.md](../ARCHITECTURE.md)
- **Command Implementation**: [development/commands.md](../development/commands.md)
- **USB CDC**: [STM32 USB CDC Documentation](https://www.st.com/resource/en/application_note/dm00296349.pdf)

---

For questions on protocol implementation, consult the [Architecture Overview](overview.md) or ask your mentor.
