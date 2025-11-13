# GPIO Module

## Overview

The GPIO (General Purpose Input/Output) module provides dynamic control of digital I/O pins on the STM32H753ZI. This module enables simple functions such as LED control, button reading, and relay control.

### Purpose and Role

- Provides digital I/O control for the PATGEN test platform
- Enables dynamic pin configuration (input, output, alternate function, analog)
- Supports interrupt-driven input detection
- Manages electrical characteristics (pull-up/down, speed, output type)

### Key Capabilities

- Individual pin configuration
- Multiple modes: Input, Output, Alternate Function, Analog
- Configurable pull resistors, output type, and speed
- Interrupt support on rising/falling/both edges
- Dynamic reconfiguration at runtime

## Features

### Pin Modes

| Mode               | Description                                      |
|--------------------|--------------------------------------------------|
| Input              | Read external digital signals                    |
| Output             | Drive external devices (LEDs, relays)            |
| Alternate Function | Used by peripherals (UART, SPI, I2C)            |
| Analog             | Used by ADC/DAC                                  |

### Output Types

- **Push-Pull**: Actively drives both HIGH and LOW
- **Open-Drain**: Actively drives LOW, HIGH-Z for HIGH (requires pull-up)

### Pull Resistors

- **None**: No internal pull resistor
- **Pull-Up**: Internal pull-up resistor to VDD
- **Pull-Down**: Internal pull-down resistor to GND

### Speed Settings

| Speed      | Frequency Range | Use Case                        |
|------------|-----------------|---------------------------------|
| Low        | Up to 8 MHz     | Low-speed signals, power saving |
| Medium     | Up to 50 MHz    | General purpose I/O             |
| High       | Up to 100 MHz   | High-speed communication        |
| Very High  | Up to 180 MHz   | Very high-speed interfaces      |

### Interrupt Modes

- **Rising edge**: Trigger on LOW-to-HIGH transition
- **Falling edge**: Trigger on HIGH-to-LOW transition
- **Both edges**: Trigger on any transition

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- initGpio(), writeGpio(), readGpio()
+---------------------------+
| Service Layer             |  <- Pin management, interrupt handling
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS mutex for pin access protection
+---------------------------+
| HAL Driver Layer          |  <- STM32 HAL GPIO functions
+---------------------------+
| Hardware (GPIO)           |
+---------------------------+
```

### FreeRTOS Integration

- **Task**: `Task_GPIO`
- **Synchronization**:
    - **Mutex**: Protects shared pin access
    - **Interrupts**: For event detection

## API Reference

### Initialization

#### `ENGpioError_t initGpio(const STGpioConfig_t* pstConfig)`

**Configuration Structure:**

```c
typedef struct {
    uint8_t ui8Pin;            // Pin identifier (PA5, PB3, etc.)
    uint8_t ui8Mode;           // 0=Input, 1=Output, 2=Alternate, 3=Analog
    uint8_t ui8OutputType;     // 0=Push-Pull, 1=Open-Drain
    uint8_t ui8Pull;           // 0=None, 1=Pull-Up, 2=Pull-Down
    uint8_t ui8Speed;          // 0=Low, 1=Medium, 2=High, 3=Very High
    uint8_t ui8InitialState;   // 0=LOW, 1=HIGH
    uint8_t ui8IrqEdge;        // 0=None, 1=Rising, 2=Falling, 3=Both
} STGpioConfig_t;
```

**Returns:**

- `0x00`: Success
- `0x17`: Invalid parameter

---

### Write Output

#### `ENGpioError_t writeGpio(uint8_t ui8Pin, uint8_t ui8State)`

Sets the logical state of an output pin.

**Parameters:**

- `ui8Pin`: Pin number
- `ui8State`: 0=LOW, 1=HIGH

**Returns:**

- `0x00`: Success
- `0x17`: Invalid parameter

---

### Read Input

#### `ENGpioError_t readGpio(uint8_t ui8Pin, uint8_t* pui8State)`

Reads the logical state of an input pin.

**Parameters:**

- `ui8Pin`: Pin number
- `pui8State`: Pointer to store state

**Returns:**

- `0x00`: Success
- `0x17`: Invalid parameter

## Configuration

### Configuration Examples

**Output pin (LED control):**

```c
STGpioConfig_t config = {
    .ui8Pin = GPIO_PIN_PC13,     // LED pin
    .ui8Mode = 1,                // Output
    .ui8OutputType = 0,          // Push-Pull
    .ui8Pull = 0,                // None
    .ui8Speed = 0,               // Low speed
    .ui8InitialState = 0,        // Start LOW
    .ui8IrqEdge = 0              // No interrupt
};
initGpio(&config);
```

**Input pin with interrupt (button):**

```c
STGpioConfig_t config = {
    .ui8Pin = GPIO_PIN_PA0,      // User button
    .ui8Mode = 0,                // Input
    .ui8OutputType = 0,          // N/A for input
    .ui8Pull = 2,                // Pull-Down
    .ui8Speed = 0,               // N/A for input
    .ui8InitialState = 0,        // N/A for input
    .ui8IrqEdge = 1              // Rising edge
};
initGpio(&config);
```

## Usage Examples

### Example 1: Toggle LED

```c
// Initialize LED pin
STGpioConfig_t led_config = {
    .ui8Pin = GPIO_PIN_PC13,
    .ui8Mode = 1,                // Output
    .ui8OutputType = 0,          // Push-Pull
    .ui8Pull = 0,
    .ui8Speed = 0,
    .ui8InitialState = 0,
    .ui8IrqEdge = 0
};
initGpio(&led_config);

// Toggle LED
writeGpio(GPIO_PIN_PC13, 1);    // Turn ON
vTaskDelay(pdMS_TO_TICKS(500));
writeGpio(GPIO_PIN_PC13, 0);    // Turn OFF
```

### Example 2: Read Button State

```c
uint8_t button_state;
readGpio(GPIO_PIN_PA0, &button_state);

if (button_state == 1) {
    printf("Button pressed\n");
}
```

## Error Handling

### Error Codes

| Code (Hex) | Name                   | Description          |
|------------|------------------------|----------------------|
| 0x00       | ERR_NONE               | Success              |
| 0x17       | ERR_INVALID_PARAM      | Invalid parameter    |
| 0x18       | ERR_BUSY               | Resource busy        |

## Testing

### Unit Test Strategy

- Initialization tests
- Write operation tests
- Read operation tests
- Interrupt configuration tests

### Mock Requirements

- `HAL_GPIO_*` functions (HAL GPIO drivers)
- `HAL_EXTI_*` functions (for interrupts)
- FreeRTOS functions (osMutexAcquire, osMutexRelease, etc.)

## References

### Related Modules

- **[Command Manager](command_manager.md)**: Dispatches opcode 0x09
- **[Monitoring Module](monitoring.md)**: Logs GPIO events

### Opcodes

| Opcode | Command       | Description          |
|--------|---------------|----------------------|
| 0x09   | CONFIG_GPIO   | Configure GPIO pin   |
| 0x0A   | READ_GPIO     | Read GPIO state      |
