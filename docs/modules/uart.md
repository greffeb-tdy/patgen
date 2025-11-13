# UART Module

## Overview

The UART (Universal Asynchronous Receiver Transmitter) module enables serial communication with external peripherals via the STM32H753ZI UART interfaces. This module is a fundamental component of the PATGEN system, allowing communication with devices such as GPS modules, serial sensors, and other microcontrollers.

### Purpose and Role

- Provides serial communication capabilities for the PATGEN test platform
- Enables transmission and reception of data via UART protocol
- Supports dynamic configuration of communication parameters
- Manages error detection and recovery for reliable data exchange

### Key Capabilities

- Multiple UART instances (USART1, USART2, USART3)
- Dynamic parameter reconfiguration (baudrate, parity, data bits, stop bits)
- Multiple transmission modes (Polling, Interrupt, DMA)
- Comprehensive error handling (framing, overrun, parity errors)
- FreeRTOS integration for concurrent operations

## Features

### Supported Baudrates

The module supports a wide range of baudrates from 9600 bps to 3 Mbps:

- **Standard rates**: 9600, 19200, 38400, 57600, 115200 bps
- **High-speed rates**: 230400, 460800, 921600 bps
- **Ultra-high-speed rates**: 1 Mbps, 1.5 Mbps, 2 Mbps, 3 Mbps
- **Custom rates**: Any value between 9600 and 3 Mbps (validated by firmware)

### Data Format Configuration

- **Data bits**: 7, 8, or 9 bits
- **Stop bits**: 1 or 2 bits
- **Parity**: None, Even, or Odd
- **Flow control**: None or RTS/CTS hardware flow control

### Transmission Modes

1. **Polling Mode**: CPU actively waits for transmission completion (simple but blocking)
2. **Interrupt Mode**: Transmission handled by interrupts (non-blocking, CPU-efficient)
3. **DMA Mode**: Direct Memory Access for high-throughput transfers (most efficient)

### Timeout Management

- **Default timeout**: 100 ms
- **Configurable range**: 1 ms to 5000 ms (1 ms step)
- Detects communication delays and prevents system lockup

## Architecture

### Module Design

The UART module is structured in four layers:

```
+---------------------------+
| Application API           |  <- initUart(), writeUart(), readUart()
+---------------------------+
| Service Layer             |  <- Protocol handling, error management
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS synchronization, queue management
+---------------------------+
| HAL Driver Layer          |  <- STM32 HAL UART functions
+---------------------------+
| Hardware (UART)           |
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    PC[PC] --> Comm[Communication Module]
    Comm --> CmdMgr[Command Manager]
    CmdMgr --> UART[UART Module]
    UART --> Device[External Device]
    UART --> Monitor[Monitoring Module]
    Monitor --> Comm
```

### State Flow

1. **Initialization**: Configure UART parameters and GPIO pins
2. **Ready**: Waiting for transmission/reception commands
3. **Transmitting**: Sending data via TX line
4. **Receiving**: Receiving data via RX line
5. **Error**: Handling framing, overrun, or parity errors

### FreeRTOS Integration

- **Task**: `Task_UART` handles UART operations
- **Queues**:
    - `Queue_UART_RX`: Reception queue for incoming data
    - `Queue_UART_TX`: Transmission queue for outgoing data
- **Synchronization**:
    - **Semaphore**: Signals data reception completion
    - **Mutex**: Protects shared buffer access

## API Reference

### Initialization

#### `ENStatus_t initUart(const STUartConfig_t* pstConfig)`

Initializes the UART interface with specified parameters.

**Parameters:**

- `pstConfig`: Pointer to configuration structure

**Configuration Structure:**

```c
typedef struct {
    uint8_t ui8UartInstance;    // 1 = USART1, 2 = USART2, 3 = USART3
    uint32_t ui32Baudrate;      // e.g., 9600, 115200, 1000000
    uint8_t ui8DataBits;        // 7, 8, or 9
    uint8_t ui8StopBits;        // 1 or 2
    uint8_t ui8Parity;          // 0=None, 1=Even, 2=Odd
    uint8_t ui8Mode;            // 0=Polling, 1=Interrupt, 2=DMA
    uint8_t ui8FlowCtrl;        // 0=None, 1=RTS/CTS
    uint32_t ui32TimeoutMs;     // Timeout: 1-5000 ms
} STUartConfig_t;
```

**Returns:**

- `0x00`: Success
- `0x05`: Invalid parameter

**Processing:**

1. Activates USART clock
2. Configures associated GPIO pins
3. Initializes USARTx registers
4. Configures interrupts or DMA if enabled

---

### Transmission

#### `ENUartError_t writeUart(uint8_t ui8UartInstance, const uint8_t* pui8Data, uint32_t ui32Length, uint32_t ui32TimeoutMs)`

Sends a UART frame to an external peripheral.

**Parameters:**

- `ui8UartInstance`: UART instance (1, 2, or 3)
- `pui8Data`: Pointer to data buffer
- `ui32Length`: Data size in bytes
- `ui32TimeoutMs`: Maximum wait time

**Returns:**

- `0x00`: Success
- `0x01`: Timeout
- `0x03`: Overrun error
- `0x0D`: Busy

**Processing:**

1. Transmits via DMA or interrupt mode
2. Waits for transmission completion or timeout
3. Checks error flags

---

### Reception

#### `ENUartError_t readUart(uint8_t ui8UartInstance, uint8_t* pui8Buffer, uint32_t ui32MaxLength, uint32_t ui32TimeoutMs, uint32_t* pui32ReadLen)`

Reads a received UART frame.

**Parameters:**

- `ui8UartInstance`: UART instance
- `pui8Buffer`: Reception buffer pointer
- `ui32MaxLength`: Maximum bytes to read
- `ui32TimeoutMs`: Wait timeout
- `pui32ReadLen`: Pointer to store actual bytes read

**Returns:**

- `0x00`: Success
- `0x01`: Timeout
- `0x02`: Framing error
- `0x04`: Parity error

**Processing:**

1. Waits for reception via interrupt or DMA
2. Reads data from buffer
3. Verifies frame integrity

---

### Dynamic Configuration

#### `ENUartError_t setUartBaudrate(uint8_t ui8UartInstance, uint32_t ui32Baudrate)`

Dynamically changes the baudrate without full reinitialization.

**Parameters:**

- `ui8UartInstance`: UART instance
- `ui32Baudrate`: New baudrate value

**Returns:**

- `0x00`: Success
- `0x05`: Invalid parameter

**Processing:**

1. Updates USARTx registers
2. Reconfigures timers if necessary

## Configuration

### Pin Mappings

| UART Instance | TX Pin | RX Pin | RTS Pin | CTS Pin |
|---------------|--------|--------|---------|---------|
| USART1        | PA9    | PA10   | PA12    | PA11    |
| USART2        | PA2    | PA3    | PA1     | PA0     |
| USART3        | PB10   | PB11   | PB14    | PB13    |

### Initialization Sequence

1. **Clock activation**: Enable USART peripheral clock via RCC
2. **GPIO configuration**: Set TX/RX pins to Alternate Function mode
3. **Register initialization**:
    - Set baudrate via BRR register
    - Configure data bits, stop bits, parity
    - Enable TX and RX
4. **Interrupt/DMA setup** (if enabled)
5. **Enable USART peripheral**

### Configuration Examples

**Standard 115200 baud, 8N1:**

```c
STUartConfig_t config = {
    .ui8UartInstance = 1,           // USART1
    .ui32Baudrate = 115200,
    .ui8DataBits = 8,
    .ui8StopBits = 1,
    .ui8Parity = 0,                 // None
    .ui8Mode = 2,                   // DMA
    .ui8FlowCtrl = 0,               // None
    .ui32TimeoutMs = 100
};
initUart(&config);
```

**High-speed 1 Mbps with flow control:**

```c
STUartConfig_t config = {
    .ui8UartInstance = 2,           // USART2
    .ui32Baudrate = 1000000,        // 1 Mbps
    .ui8DataBits = 8,
    .ui8StopBits = 1,
    .ui8Parity = 0,
    .ui8Mode = 2,                   // DMA
    .ui8FlowCtrl = 1,               // RTS/CTS
    .ui32TimeoutMs = 50
};
initUart(&config);
```

## Usage Examples

### Example 1: Simple UART Transmission

```c
// Initialize UART
STUartConfig_t config = {
    .ui8UartInstance = 1,
    .ui32Baudrate = 115200,
    .ui8DataBits = 8,
    .ui8StopBits = 1,
    .ui8Parity = 0,
    .ui8Mode = 1,           // Interrupt mode
    .ui8FlowCtrl = 0,
    .ui32TimeoutMs = 100
};

if (initUart(&config) != 0x00) {
    // Handle initialization error
    return;
}

// Send data
uint8_t data[] = "Hello UART!";
ENUartError_t result = writeUart(1, data, sizeof(data), 100);

if (result != 0x00) {
    // Handle transmission error
}
```

### Example 2: UART Reception with Timeout

```c
uint8_t rx_buffer[256];
uint32_t bytes_read = 0;

ENUartError_t result = readUart(1, rx_buffer, 256, 500, &bytes_read);

if (result == 0x00) {
    // Process received data
    printf("Received %lu bytes\n", bytes_read);
} else if (result == 0x01) {
    // Timeout occurred
    printf("No data received within timeout\n");
} else {
    // Other error
    printf("Reception error: 0x%02X\n", result);
}
```

### Example 3: Dynamic Baudrate Change

```c
// Initially configured at 115200 baud
// Change to 9600 baud for slow device
if (setUartBaudrate(1, 9600) == 0x00) {
    printf("Baudrate changed to 9600\n");
}

// Communicate at 9600 baud
// ...

// Switch back to 115200
setUartBaudrate(1, 115200);
```

## Error Handling

### Error Codes

| Code (Hex) | Name                    | Detection Source | Description                    |
|------------|-------------------------|------------------|--------------------------------|
| 0x00       | ERR_NONE                | -                | Success, no error              |
| 0x01       | ERR_UART_TIMEOUT        | Software timer   | Transmission/reception timeout |
| 0x02       | ERR_UART_FRAMING        | USART flag (FE)  | Frame structure error          |
| 0x03       | ERR_UART_OVERRUN        | USART flag (ORE) | Reception buffer overflow      |
| 0x04       | ERR_UART_PARITY         | USART flag (PE)  | Parity check failed            |
| 0x05       | ERR_UART_INVALID_PARAM  | Software check   | Invalid configuration parameter|
| 0x06       | ERR_UART_BUSY           | Mutex/flag       | Resource currently in use      |

### Error Handling Strategy

**Timeout Errors (0x01):**

- Verify connection to external device
- Check baudrate matching
- Increase timeout value if necessary

**Framing Errors (0x02):**

- Check baudrate mismatch
- Verify data/stop bits configuration
- Check cable integrity and grounding

**Overrun Errors (0x03):**

- Reduce data transmission rate
- Increase buffer size
- Use DMA mode for higher throughput

**Parity Errors (0x04):**

- Verify parity configuration matches both devices
- Check for electrical noise
- Reduce baudrate if persistent

**Invalid Parameter (0x05):**

- Validate all configuration values before calling `initUart()`
- Check that baudrate is within supported range

**Busy (0x06):**

- Wait for current operation to complete
- Use FreeRTOS mutex to coordinate access

### Troubleshooting

**No data received:**

1. Check TX/RX pin connections (TX->RX, RX->TX crossover)
2. Verify baudrate, data bits, stop bits, parity match
3. Check GPIO alternate function configuration
4. Verify USART clock is enabled

**Garbled data:**

1. Baudrate mismatch - verify both sides use same rate
2. Electrical noise - add pull-up/pull-down resistors
3. Cable length too long - use shorter cable or reduce baudrate

## Testing

### Unit Test Strategy

The UART module is tested using the Ceedling framework with mocked HAL dependencies.

**Test Categories:**

1. **Initialization tests**: Verify proper configuration
2. **Transmission tests**: Validate data sending
3. **Reception tests**: Validate data receiving
4. **Error handling tests**: Simulate error conditions
5. **Baudrate change tests**: Dynamic reconfiguration

### Mock Requirements

Using CMock, the following dependencies are mocked:

- `HAL_UART_*` functions (HAL UART drivers)
- `HAL_GPIO_*` functions (GPIO configuration)
- `HAL_RCC_*` functions (Clock control)
- `HAL_DMA_*` functions (DMA configuration, if used)
- FreeRTOS functions (xQueueSend, xSemaphoreTake, etc.)

### Sample Test Cases

**Test file location:** `Tests/test_unit/test/test_uart.c`

```c
#include "unity.h"
#include "uart.h"
#include "mock_stm32h7xx_hal_uart.h"
#include "mock_cmsis_os.h"

void test_uart_init_success(void) {
    STUartConfig_t config = {
        .ui8UartInstance = 1,
        .ui32Baudrate = 115200,
        .ui8DataBits = 8,
        .ui8StopBits = 1,
        .ui8Parity = 0,
        .ui8Mode = 0,
        .ui8FlowCtrl = 0,
        .ui32TimeoutMs = 100
    };

    // Expect HAL initialization
    HAL_UART_Init_ExpectAndReturn(&huart1, HAL_OK);

    // Expect mutex creation
    osMutexNew_ExpectAndReturn(NULL, osMutexAttr);

    ENStatus_t result = initUart(&config);
    TEST_ASSERT_EQUAL(0x00, result);
}

void test_uart_write_timeout(void) {
    uint8_t data[] = "Test";

    // Mock mutex acquire
    osMutexAcquire_ExpectAndReturn(uart_mutex, 100, osOK);

    // Mock timeout scenario
    HAL_UART_Transmit_ExpectAndReturn(&huart1, data, 4, 100, HAL_TIMEOUT);

    // Mock mutex release
    osMutexRelease_ExpectAndReturn(uart_mutex, osOK);

    ENUartError_t result = writeUart(1, data, 4, 100);
    TEST_ASSERT_EQUAL(0x01, result);  // ERR_UART_TIMEOUT
}
```

### Integration Testing

Since low-level drivers are not unit tested directly, validation occurs through:

1. **Hardware-in-the-loop (HIL) testing**: Actual communication with devices on target hardware
2. **Loopback tests**: TX connected to RX for self-testing
3. **Oscilloscope verification**: Signal integrity and timing analysis

## References

### Related Modules

- **[Communication Module](communication.md)**: Receives `WRITE_UART` and `READ_UART` commands from PC
- **[Command Manager](command_manager.md)**: Dispatches UART commands (opcodes 0x01, 0x02)
- **[Monitoring Module](monitoring.md)**: Logs UART events and errors
- **[Memory Module](memory.md)**: Stores UART responses if enabled

### External Documentation

- [STM32H753ZI Datasheet](https://www.st.com/resource/en/datasheet/stm32h753zi.pdf)
- [STM32H7 Reference Manual (RM0433)](https://www.st.com/resource/en/reference_manual/rm0433-stm32h742-stm32h743753-and-stm32h750-value-line-advanced-armbased-32bit-mcus-stmicroelectronics.pdf) - USART chapter
- [STM32H7 HAL and Low-Layer Drivers User Manual](https://www.st.com/resource/en/user_manual/um2217-description-of-stm32h7-hal-and-lowlayer-drivers-stmicroelectronics.pdf)

### Internal Documentation

- [ARCHITECTURE.md](../ARCHITECTURE.md): Complete system architecture
- [Communication Protocol](../architecture/protocol.md): Frame format and opcodes
- [Development Guide: Adding Commands](../development/commands.md)

### Opcodes

| Opcode | Command      | Description                    |
|--------|--------------|--------------------------------|
| 0x01   | WRITE_UART   | Transmit data via UART         |
| 0x02   | READ_UART    | Receive data from UART         |

### Technical Specifications

- **Target MCU**: STM32H753ZI (Cortex-M7 @ 480 MHz)
- **Development Tool**: STM32CubeIDE
- **Testing Framework**: Ceedling + Unity + CMock
- **RTOS**: FreeRTOS
