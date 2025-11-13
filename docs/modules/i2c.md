# I2C Module

## Overview

The I2C (Inter-Integrated Circuit) module enables multi-master, multi-slave serial communication with external peripherals via the STM32H753ZI I2C interfaces. This module is essential for communicating with sensors, EEPROM memories, and display controllers.

### Purpose and Role

- Provides I2C bus communication for the PATGEN test platform
- Supports multiple slave devices on a single bus
- Enables register-level and block-level data transfers
- Manages bus arbitration and error recovery

### Key Capabilities

- Multiple I2C instances (I2C1, I2C2, I2C3)
- 7-bit and 10-bit slave addressing
- Multiple speed modes: Standard (100 kHz), Fast (400 kHz), Fast Plus (1 MHz)
- Bus scanning for device detection
- Multi-slave support with dynamic addressing

## Features

### Supported Clock Speeds

| Mode              | Speed    | Description                              |
|-------------------|----------|------------------------------------------|
| Standard Mode     | 100 kHz  | Basic I2C operation, most compatible     |
| Fast Mode         | 400 kHz  | High-speed operation for faster transfers|
| Fast Mode Plus    | 1 MHz    | Ultra-high-speed mode                    |
| High-Speed Mode*  | 3.4 MHz  | Requires compatible peripherals and config|

\* High-Speed Mode requires:
- Compatible slave devices
- Proper pull-up resistor configuration
- Bus topology verification (length, capacitance)

### Addressing Modes

- **7-bit addressing**: Standard mode, addresses 0x03 to 0x77
- **10-bit addressing**: Extended mode for more devices on same bus

### Access Modes

- **Simple read**: Read data from slave
- **Simple write**: Write data to slave
- **Register read/write**: Access specific slave registers
- **Block transfer**: Sequential multi-byte operations

### Timeout Management

- **Default timeout**: 100 ms
- **Configurable range**: 1 ms to 1000 ms

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- initI2c(), writeI2c(), readI2c(), scanI2c()
+---------------------------+
| Service Layer             |  <- Transaction management, multi-slave support
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS synchronization, bus arbitration
+---------------------------+
| HAL Driver Layer          |  <- STM32 HAL I2C functions
+---------------------------+
| Hardware (I2C)            |
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    PC[PC] <--> Comm[Communication]
    Comm --> CmdMgr[Command Manager]
    CmdMgr --> I2C[I2C Module]
    I2C --> Device[I2C Slave Devices]
    I2C --> Monitor[Monitoring Module]
    Monitor --> Comm
```

### State Flow

1. **Initialization**: Configure I2C speed, mode, and GPIO
2. **Ready**: Bus idle, waiting for transaction
3. **START**: Generate start condition
4. **Addressing**: Send slave address + R/W bit
5. **Transmitting/Receiving**: Data transfer
6. **STOP**: Generate stop condition
7. **Error**: Handle NACK, timeout, arbitration lost

### FreeRTOS Integration

- **Task**: `Task_I2C`
- **Queues**:
    - `Queue_I2C_RX`: Reception queue
    - `Queue_I2C_TX`: Transmission queue
- **Synchronization**:
    - **Semaphore**: Signals transaction completion
    - **Mutex**: Protects shared bus access

## API Reference

### Initialization

#### `ENI2cError_t initI2c(const STI2cConfig_t* pstConfig)`

Initializes the I2C interface.

**Configuration Structure:**

```c
typedef struct {
    uint8_t ui8Instance;      // I2C1, I2C2, I2C3
    uint8_t ui8AddrMode;      // 0=7-bit, 1=10-bit
    uint32_t ui32ClockHz;     // 100kHz, 400kHz, 1MHz, 3.4MHz
    uint32_t ui32TimeoutMs;   // Timeout: 1-1000 ms
} STI2cConfig_t;
```

**Returns:**

- `0x00`: Success
- `0x08`: Invalid parameter

---

### Write Operation

#### `ENI2cError_t writeI2c(uint8_t ui8Instance, uint8_t ui8SlaveAddr, const uint8_t* pui8Data, uint32_t ui32Length, uint32_t ui32TimeoutMs)`

Writes data to an I2C slave.

**Parameters:**

- `ui8Instance`: I2C instance (1, 2, or 3)
- `ui8SlaveAddr`: Slave address (7 or 10-bit)
- `pui8Data`: Data buffer
- `ui32Length`: Number of bytes to write
- `ui32TimeoutMs`: Maximum wait time

**Returns:**

- `0x00`: Success
- `0x07`: Timeout
- `0x09`: NACK
- `0x0A`: Arbitration lost
- `0x0B`: Bus error

---

### Read Operation

#### `ENI2cError_t readI2c(uint8_t ui8Instance, uint8_t ui8SlaveAddr, uint8_t* pui8Buffer, uint32_t ui32Length, uint32_t ui32TimeoutMs, uint32_t* pui32ReadLen)`

Reads data from an I2C slave.

**Parameters:**

- `ui8Instance`: I2C instance
- `ui8SlaveAddr`: Slave address
- `pui8Buffer`: Reception buffer
- `ui32Length`: Number of bytes to read
- `ui32TimeoutMs`: Timeout
- `pui32ReadLen`: Actual bytes read

**Returns:**

- `0x00`: Success
- `0x07`: Timeout
- `0x09`: NACK
- `0x0A`: Arbitration lost

---

### Bus Scanning

#### `ENI2cError_t scanI2c(uint8_t ui8Instance, uint8_t* pui8Found, uint8_t ui8Max, uint8_t* pui8Count)`

Scans the I2C bus to detect active devices.

**Parameters:**

- `ui8Instance`: I2C instance
- `pui8Found`: Array to store detected addresses
- `ui8Max`: Maximum array size
- `pui8Count`: Number of devices detected

**Returns:**

- Number of devices found

**Processing:**

- Tests addresses from 0x03 to 0x77
- Devices responding with ACK are recorded
- NACK addresses are ignored

## Configuration

### Pin Mappings

| I2C Instance | SCL Pin | SDA Pin |
|--------------|---------|---------|
| I2C1         | PB6     | PB7     |
| I2C2         | PB10    | PB11    |
| I2C3         | PC0     | PC1     |

### Initialization Sequence

1. **Clock activation**: Enable I2C peripheral clock
2. **GPIO configuration**: Set SCL/SDA to Alternate Function with Open-Drain
3. **Register initialization**:
    - Set timing registers for desired speed
    - Configure addressing mode
    - Enable clock stretching
4. **Interrupt/DMA setup** (if enabled)
5. **Enable I2C peripheral**

### Configuration Examples

**Standard Mode, 100 kHz:**

```c
STI2cConfig_t config = {
    .ui8Instance = 1,         // I2C1
    .ui8AddrMode = 0,         // 7-bit addressing
    .ui32ClockHz = 100000,    // 100 kHz
    .ui32TimeoutMs = 100
};
initI2c(&config);
```

**Fast Mode Plus, 1 MHz:**

```c
STI2cConfig_t config = {
    .ui8Instance = 2,
    .ui8AddrMode = 0,
    .ui32ClockHz = 1000000,   // 1 MHz
    .ui32TimeoutMs = 50
};
initI2c(&config);
```

## Usage Examples

### Example 1: Read from EEPROM

```c
// Initialize I2C
STI2cConfig_t config = {
    .ui8Instance = 1,
    .ui8AddrMode = 0,
    .ui32ClockHz = 400000,    // 400 kHz Fast Mode
    .ui32TimeoutMs = 100
};
initI2c(&config);

// Read 16 bytes from address 0x50
uint8_t data[16];
uint32_t bytes_read;
ENI2cError_t result = readI2c(1, 0x50, data, 16, 100, &bytes_read);

if (result == 0x00) {
    // Process data
}
```

### Example 2: Write to Sensor Register

```c
uint8_t slave_addr = 0x48;       // Temperature sensor
uint8_t reg_data[] = {0x01, 0x60}; // Register 0x01, value 0x60

ENI2cError_t result = writeI2c(1, slave_addr, reg_data, 2, 100);

if (result != 0x00) {
    // Handle error
}
```

### Example 3: Scan I2C Bus

```c
uint8_t found_devices[128];
uint8_t device_count = 0;

scanI2c(1, found_devices, 128, &device_count);

printf("Found %d devices:\n", device_count);
for (uint8_t i = 0; i < device_count; i++) {
    printf("  0x%02X\n", found_devices[i]);
}
```

## Error Handling

### Error Codes

| Code (Hex) | Name                        | Detection      | Description                    |
|------------|-----------------------------|----------------|--------------------------------|
| 0x00       | ERR_NONE                    | -              | Success                        |
| 0x07       | ERR_I2C_TIMEOUT             | Software timer | Transaction timeout            |
| 0x08       | ERR_I2C_INVALID_PARAM       | Software check | Invalid parameter              |
| 0x09       | ERR_I2C_NACK                | I2C flag       | Slave not responding           |
| 0x0A       | ERR_I2C_ARBITRATION_LOST    | I2C flag       | Bus collision                  |
| 0x0B       | ERR_I2C_BUS_ERROR           | I2C flag       | Bus error                      |

### Error Handling Strategy

**NACK (0x09):**

- Verify slave address is correct
- Check if slave device is powered
- Ensure proper pull-up resistors on SDA/SCL

**Arbitration Lost (0x0A):**

- Multiple masters on bus - implement retry logic
- Check for bus contention
- Review timing and bus loading

**Timeout (0x07):**

- Increase timeout value
- Verify clock stretching support
- Check for clock line issues

## Testing

### Unit Test Strategy

**Test Categories:**

1. Initialization tests
2. Write operation tests
3. Read operation tests
4. Bus scanning tests
5. Error condition tests
6. Multi-slave tests

### Mock Requirements

- `HAL_I2C_*` functions (HAL I2C drivers)
- `HAL_GPIO_*` functions
- `HAL_RCC_*` functions
- FreeRTOS functions (osMutexAcquire, osMutexRelease, osSemaphoreAcquire, etc.)

### Sample Test Cases

**Test file location:** `Tests/test_unit/test/test_i2c.c`

```c
#include "unity.h"
#include "i2c.h"
#include "mock_stm32h7xx_hal_i2c.h"
#include "mock_cmsis_os.h"

void test_i2c_read_success(void) {
    uint8_t buffer[10];
    uint32_t bytes_read;

    // Mock mutex acquire
    osMutexAcquire_ExpectAndReturn(i2c_mutex, 100, osOK);

    // Mock HAL receive
    HAL_I2C_Master_Receive_ExpectAndReturn(&hi2c1, 0x50 << 1, buffer, 10, 100, HAL_OK);

    // Mock mutex release
    osMutexRelease_ExpectAndReturn(i2c_mutex, osOK);

    ENI2cError_t result = readI2c(1, 0x50, buffer, 10, 100, &bytes_read);
    TEST_ASSERT_EQUAL(0x00, result);
}
```

## References

### Related Modules

- **[Communication Module](communication.md)**: Receives I2C commands
- **[Command Manager](command_manager.md)**: Dispatches opcodes 0x03, 0x04
- **[Monitoring Module](monitoring.md)**: Logs I2C events
- **[Flashing Module](flashing.md)**: Uses I2C for EEPROM programming

### External Documentation

- [I2C Specification](https://www.nxp.com/docs/en/user-guide/UM10204.pdf)
- [STM32H7 Reference Manual](https://www.st.com/resource/en/reference_manual/rm0433-stm32h742-stm32h743753-and-stm32h750-value-line-advanced-armbased-32bit-mcus-stmicroelectronics.pdf) - I2C chapter

### Opcodes

| Opcode | Command    | Description         |
|--------|------------|---------------------|
| 0x03   | WRITE_I2C  | Write to I2C device |
| 0x04   | READ_I2C   | Read from I2C device|
