# SPI Module

## Overview

The SPI (Serial Peripheral Interface) module enables high-speed synchronous serial communication with external peripherals via the STM32H753ZI SPI interfaces. This module supports both full-duplex and half-duplex communication modes for devices such as flash memories, DACs, and displays.

### Purpose and Role

- Provides synchronous serial communication for the PATGEN test platform
- Enables full-duplex and half-duplex data transfers
- Supports flexible clock speeds from 100 kHz to 50 MHz
- Manages multiple SPI modes (0-3) and data formats

### Key Capabilities

- Multiple SPI instances (SPI1, SPI2, SPI3)
- Configurable clock speed, data size, and bit order
- Four SPI modes (combinations of CPOL/CPHA)
- Optional hardware CRC calculation
- Full-duplex and half-duplex operation
- DMA and interrupt-driven transfers

## Features

### SPI Modes

Supports all four standard SPI modes defined by CPOL (Clock Polarity) and CPHA (Clock Phase):

| Mode | CPOL | CPHA | Description                               |
|------|------|------|-------------------------------------------|
| 0    | 0    | 0    | Clock idle low, data captured on rising edge   |
| 1    | 0    | 1    | Clock idle low, data captured on falling edge  |
| 2    | 1    | 0    | Clock idle high, data captured on falling edge |
| 3    | 1    | 1    | Clock idle high, data captured on rising edge  |

### Clock Speed Range

- **Minimum**: 100 kHz
- **Maximum**: 50 MHz (depends on peripheral and bus topology)
- **Configuration**: Programmable via prescaler, no fixed steps

### Data Size

- **Range**: 4 bits to 16 bits per transfer
- **Most common**: 8 bits and 16 bits
- **Note**: Non-standard sizes require software encoding/decoding if not supported by hardware

### Additional Features

- **Bit order**: MSB-first (default) or LSB-first
- **Transfer type**: Full-duplex or half-duplex
- **CRC**: Optional hardware CRC for data integrity
- **Timeout**: Configurable (default 100 ms, range 1-5000 ms)

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- initSpi(), transmitSpi(), receiveSpi(), transferSpi()
+---------------------------+
| Service Layer             |  <- Mode control, CRC handling, error management
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS synchronization, mutex protection
+---------------------------+
| HAL Driver Layer          |  <- STM32 HAL SPI functions
+---------------------------+
| Hardware (SPI)            |
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    PC[PC] --> Comm[Communication]
    Comm --> CmdMgr[Command Manager]
    CmdMgr --> SPI[SPI Module]
    SPI --> Device[External SPI Device]
    SPI --> Monitor[Monitoring Module]
    Monitor --> Comm
```

### State Flow

1. **Initialization**: Configure SPI parameters and GPIO pins
2. **Ready**: Waiting for transmission command
3. **Transmitting**: Sending data on MOSI line
4. **Receiving**: Reading data from MISO line
5. **Transfer (Full-Duplex)**: Simultaneous TX and RX
6. **Error**: Handling overflow, underrun, or CRC errors

### FreeRTOS Integration

- **Task**: `Task_SPI` handles SPI operations
- **Queues**:
    - `Queue_SPI_RX`: Reception queue
    - `Queue_SPI_TX`: Transmission queue
- **Synchronization**:
    - **Semaphore**: Signals transaction completion
    - **Mutex**: Protects shared bus access

## API Reference

### Initialization

#### `ENSpiError_t initSpi(const STSpiConfig_t* pstConfig)`

Initializes the SPI interface with specified parameters.

**Configuration Structure:**

```c
typedef struct {
    uint8_t ui8Instance;      // 1 = SPI1, 2 = SPI2, 3 = SPI3
    uint32_t ui32ClockHz;     // Clock speed in Hz
    uint8_t ui8DataBits;      // 4 to 16 bits
    uint8_t ui8Mode;          // Mode 0 to 3 (CPOL/CPHA)
    uint8_t ui8BitOrder;      // 0=MSB first, 1=LSB first
    uint8_t ui8Duplex;        // 0=Full, 1=Half
    uint8_t bCrcEnable;       // 0=disabled, 1=enabled
    uint32_t ui32TimeoutMs;   // Timeout: 1-5000 ms
} STSpiConfig_t;
```

**Returns:**

- `0x00`: Success
- `0x05`: Invalid parameter

---

### Transmission

#### `ENSpiError_t transmitSpi(uint8_t ui8Instance, const uint8_t* pui8Data, uint32_t ui32Length, uint32_t ui32TimeoutMs)`

Sends data via SPI (half-duplex mode).

**Parameters:**

- `ui8Instance`: SPI instance (1, 2, or 3)
- `pui8Data`: Pointer to data buffer
- `ui32Length`: Number of bytes to send
- `ui32TimeoutMs`: Maximum wait time

**Returns:**

- `0x00`: Success
- `0x0C`: Timeout
- `0x0D`: Invalid parameter
- `0x0F`: Underrun error

---

### Reception

#### `ENSpiError_t receiveSpi(uint8_t ui8Instance, uint8_t* pui8Buffer, uint32_t ui32Length, uint32_t ui32TimeoutMs, uint32_t* pui32ReadLen)`

Receives data via SPI (half-duplex mode).

**Parameters:**

- `ui8Instance`: SPI instance
- `pui8Buffer`: Reception buffer
- `ui32Length`: Maximum bytes to read
- `ui32TimeoutMs`: Wait timeout
- `pui32ReadLen`: Actual bytes read

**Returns:**

- `0x00`: Success
- `0x0C`: Timeout
- `0x0E`: Overflow error

---

### Full-Duplex Transfer

#### `ENSpiError_t transferSpi(uint8_t ui8Instance, const uint8_t* pui8Tx, uint8_t* pui8Rx, uint32_t ui32Length, uint32_t ui32TimeoutMs)`

Performs simultaneous transmission and reception (full-duplex).

**Parameters:**

- `ui8Instance`: SPI instance
- `pui8Tx`: Transmit data buffer
- `pui8Rx`: Receive data buffer
- `ui32Length`: Transaction size
- `ui32TimeoutMs`: Timeout

**Returns:**

- `0x00`: Success
- `0x0C`: Timeout
- `0x0D`: Invalid parameter
- `0x0E`: Overflow
- `0x0F`: Underrun

## Configuration

### Pin Mappings

| SPI Instance | SCK Pin | MISO Pin | MOSI Pin | NSS Pin |
|--------------|---------|----------|----------|---------|
| SPI1         | PA5     | PA6      | PA7      | PA4     |
| SPI2         | PB13    | PB14     | PB15     | PB12    |
| SPI3         | PC10    | PC11     | PC12     | PA15    |

### Initialization Sequence

1. **Clock activation**: Enable SPI peripheral clock
2. **GPIO configuration**: Set SCK, MISO, MOSI to Alternate Function
3. **Register initialization**:
    - Set clock prescaler for desired speed
    - Configure mode (CPOL/CPHA)
    - Set data size and bit order
    - Enable CRC if requested
4. **Interrupt/DMA setup** (if enabled)
5. **Enable SPI peripheral**

### Configuration Examples

**Standard 1 MHz, Mode 0, 8-bit:**

```c
STSpiConfig_t config = {
    .ui8Instance = 1,         // SPI1
    .ui32ClockHz = 1000000,   // 1 MHz
    .ui8DataBits = 8,
    .ui8Mode = 0,             // CPOL=0, CPHA=0
    .ui8BitOrder = 0,         // MSB first
    .ui8Duplex = 0,           // Full-duplex
    .bCrcEnable = 0,
    .ui32TimeoutMs = 100
};
initSpi(&config);
```

**High-speed 10 MHz with CRC:**

```c
STSpiConfig_t config = {
    .ui8Instance = 2,
    .ui32ClockHz = 10000000,  // 10 MHz
    .ui8DataBits = 8,
    .ui8Mode = 3,             // CPOL=1, CPHA=1
    .ui8BitOrder = 0,
    .bCrcEnable = 1,          // Hardware CRC enabled
    .ui8Duplex = 0,
    .ui32TimeoutMs = 50
};
initSpi(&config);
```

## Usage Examples

### Example 1: Simple SPI Write

```c
// Initialize SPI
STSpiConfig_t config = {
    .ui8Instance = 1,
    .ui32ClockHz = 1000000,
    .ui8DataBits = 8,
    .ui8Mode = 0,
    .ui8BitOrder = 0,
    .ui8Duplex = 0,
    .bCrcEnable = 0,
    .ui32TimeoutMs = 100
};
initSpi(&config);

// Transmit data
uint8_t tx_data[] = {0x01, 0x02, 0x03, 0x04};
ENSpiError_t result = transmitSpi(1, tx_data, sizeof(tx_data), 100);

if (result != 0x00) {
    // Handle error
}
```

### Example 2: Full-Duplex Transaction

```c
uint8_t tx_buffer[] = {0xAA, 0xBB, 0xCC};
uint8_t rx_buffer[3] = {0};

ENSpiError_t result = transferSpi(1, tx_buffer, rx_buffer, 3, 100);

if (result == 0x00) {
    // Process received data in rx_buffer
}
```

### Example 3: Reading from SPI Flash

```c
// Send read command + address
uint8_t cmd[] = {0x03, 0x00, 0x10, 0x00};  // READ from address 0x001000
transmitSpi(1, cmd, sizeof(cmd), 100);

// Read data
uint8_t data[256];
uint32_t bytes_read;
receiveSpi(1, data, 256, 500, &bytes_read);
```

## Error Handling

### Error Codes

| Code (Hex) | Name                    | Detection         | Description                       |
|------------|-------------------------|-------------------|-----------------------------------|
| 0x00       | ERR_NONE                | -                 | Success, no error                 |
| 0x0C       | ERR_SPI_TIMEOUT         | Software timer    | Transaction timeout               |
| 0x0D       | ERR_SPI_INVALID_PARAM   | Software check    | Invalid configuration             |
| 0x0E       | ERR_SPI_OVERFLOW        | SPI flag (OVR)    | Reception buffer overflow         |
| 0x0F       | ERR_SPI_UNDERRUN        | SPI flag          | Insufficient data in TX buffer    |

### Error Handling Strategy

**Timeout (0x0C):**

- Verify slave device is responding
- Check NSS (chip select) signal
- Increase timeout value

**Overflow (0x0E):**

- Reduce clock speed
- Increase buffer size
- Use DMA mode for higher throughput

**Underrun (0x0F):**

- Ensure data is available before transmission
- Use DMA to maintain continuous data flow

## Testing

### Unit Test Strategy

The SPI module is tested using Ceedling with mocked dependencies.

**Test Categories:**

1. **Initialization tests**
2. **Transmission tests**
3. **Reception tests**
4. **Full-duplex transfer tests**
5. **Error condition tests**
6. **CRC functionality tests**

### Mock Requirements

- `HAL_SPI_*` functions (HAL SPI drivers)
- `HAL_GPIO_*` functions
- `HAL_RCC_*` functions
- `HAL_DMA_*` functions
- FreeRTOS functions (osMutexAcquire, osMutexRelease, etc.)

### Sample Test Cases

**Test file location:** `Tests/test_unit/test/test_spi.c`

```c
#include "unity.h"
#include "spi.h"
#include "mock_stm32h7xx_hal_spi.h"
#include "mock_cmsis_os.h"

void test_spi_transfer_full_duplex(void) {
    uint8_t tx[] = {0xAA, 0xBB};
    uint8_t rx[2];

    // Mock mutex acquire
    osMutexAcquire_ExpectAndReturn(spi_mutex, 100, osOK);

    // Mock HAL transfer
    HAL_SPI_TransmitReceive_ExpectAndReturn(&hspi1, tx, rx, 2, 100, HAL_OK);

    // Mock mutex release
    osMutexRelease_ExpectAndReturn(spi_mutex, osOK);

    ENSpiError_t result = transferSpi(1, tx, rx, 2, 100);
    TEST_ASSERT_EQUAL(0x00, result);
}
```

## References

### Related Modules

- **[Communication Module](communication.md)**: Receives `WRITE_SPI` and `READ_SPI` commands
- **[Command Manager](command_manager.md)**: Dispatches SPI commands (opcodes 0x05, 0x06)
- **[Monitoring Module](monitoring.md)**: Logs SPI activity and errors
- **[Flashing Module](flashing.md)**: Uses SPI for programming external flash memory

### External Documentation

- [STM32H753ZI Datasheet](https://www.st.com/resource/en/datasheet/stm32h753zi.pdf)
- [STM32H7 Reference Manual (RM0433)](https://www.st.com/resource/en/reference_manual/rm0433-stm32h742-stm32h743753-and-stm32h750-value-line-advanced-armbased-32bit-mcus-stmicroelectronics.pdf) - SPI/I2S chapter

### Opcodes

| Opcode | Command    | Description        |
|--------|------------|--------------------|
| 0x05   | WRITE_SPI  | Transmit via SPI   |
| 0x06   | READ_SPI   | Receive via SPI    |

### Technical Specifications

- **Target MCU**: STM32H753ZI
- **Development Tool**: STM32CubeIDE
- **Testing Framework**: Ceedling + Unity + CMock
- **RTOS**: FreeRTOS
