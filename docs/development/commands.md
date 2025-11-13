# Adding New Commands

Complete guide for adding new commands to PATGEN.

## Overview

Adding a new command involves:
1. Define opcode and payload format
2. Implement handler function
3. Register handler in Command Manager
4. Write unit tests
5. Document protocol
6. Test on hardware

## Step-by-Step Guide

### Step 1: Define Opcode

Edit `Modules/CommandManager/Inc/opcodes.h`:

```c
// Add new opcode
#define CMD_NEW_FEATURE  0x80
```

Choose opcode in unused range:
- `0x10-0x1F`: UART commands
- `0x20-0x2F`: I2C commands
- `0x30-0x3F`: SPI commands
- `0x40-0x4F`: CAN commands
- `0x50-0x5F`: GPIO commands
- `0x60-0x6F`: Flash commands
- `0x70-0x7F`: System commands
- `0x80-0xFF`: Available

### Step 2: Define Payload Format

Document in `docs/architecture/protocol.md`:

```markdown
### New Feature Command (0x80)

**Request Payload**:
| Byte | Description |
|------|-------------|
| 0 | Parameter 1 |
| 1-2 | Parameter 2 (uint16_t, little-endian) |

**Response Payload**:
| Byte | Description |
|------|-------------|
| 0 | Status (0x00 = success) |
| 1-4 | Result (uint32_t, little-endian) |
```

### Step 3: Implement Module (If New)

If creating new module, follow structure:

```
Modules/NewFeature/
├── Inc/
│   └── new_feature.h
└── Src/
    └── new_feature.c
```

**Header** (`new_feature.h`):
```c
#ifndef NEW_FEATURE_H
#define NEW_FEATURE_H

#include <stdint.h>

// Status codes
typedef enum {
    NEW_FEATURE_OK = 0,
    NEW_FEATURE_ERROR = -1,
} NewFeature_Status;

// Public API
void NewFeature_Init(void);
NewFeature_Status NewFeature_Execute(uint8_t param1, uint16_t param2, uint32_t *result);

#endif // NEW_FEATURE_H
```

**Implementation** (`new_feature.c`):
```c
#include "new_feature.h"
#include "stm32h7xx_hal.h"

void NewFeature_Init(void) {
    // Initialize hardware/state
}

NewFeature_Status NewFeature_Execute(uint8_t param1, uint16_t param2, uint32_t *result) {
    // Validate inputs
    if (result == NULL) {
        return NEW_FEATURE_ERROR;
    }

    // Execute feature
    *result = (uint32_t)param1 * param2;

    return NEW_FEATURE_OK;
}
```

### Step 4: Implement Command Handler

Edit `Modules/CommandManager/Src/command_manager.c`:

```c
#include "new_feature.h"

// Add handler function
static void CommandManager_HandleNewFeature(uint8_t *payload, uint16_t payload_size) {
    // Validate payload size
    if (payload_size != 3) {
        Communication_SendError(CMD_NEW_FEATURE, ERROR_INVALID_PAYLOAD);
        return;
    }

    // Parse payload
    uint8_t param1 = payload[0];
    uint16_t param2 = payload[1] | (payload[2] << 8);

    // Execute command
    uint32_t result;
    NewFeature_Status status = NewFeature_Execute(param1, param2, &result);

    // Send response
    if (status == NEW_FEATURE_OK) {
        uint8_t response[5];
        response[0] = 0x00;  // Success
        response[1] = result & 0xFF;
        response[2] = (result >> 8) & 0xFF;
        response[3] = (result >> 16) & 0xFF;
        response[4] = (result >> 24) & 0xFF;
        Communication_SendResponse(CMD_NEW_FEATURE, response, 5);
    } else {
        Communication_SendError(CMD_NEW_FEATURE, ERROR_HARDWARE);
    }
}
```

### Step 5: Register Handler

In `CommandManager_Init()`:

```c
void CommandManager_Init(void) {
    // ...existing handlers...

    // Register new handler
    CommandManager_RegisterHandler(CMD_NEW_FEATURE, CommandManager_HandleNewFeature);

    // Initialize module
    NewFeature_Init();
}
```

### Step 6: Write Unit Tests

Create `Tests/test_unit/test/test_new_feature.c`:

```c
#include "unity.h"
#include "new_feature.h"
#include "mock_stm32h7xx_hal.h"  // Mock HAL if needed

void setUp(void) {
    NewFeature_Init();
}

void tearDown(void) {
    // Cleanup if needed
}

void test_NewFeature_Execute_ShouldReturnExpectedResult(void) {
    // Arrange
    uint8_t param1 = 5;
    uint16_t param2 = 10;
    uint32_t result;

    // Act
    NewFeature_Status status = NewFeature_Execute(param1, param2, &result);

    // Assert
    TEST_ASSERT_EQUAL(NEW_FEATURE_OK, status);
    TEST_ASSERT_EQUAL(50, result);
}

void test_NewFeature_Execute_ShouldReturnErrorOnNullPointer(void) {
    // Arrange
    uint8_t param1 = 5;
    uint16_t param2 = 10;

    // Act
    NewFeature_Status status = NewFeature_Execute(param1, param2, NULL);

    // Assert
    TEST_ASSERT_EQUAL(NEW_FEATURE_ERROR, status);
}
```

Run tests:
```bash
cd Tests/test_unit
ceedling test:new_feature
```

### Step 7: Integration Test

Test on hardware:

1. Build and flash firmware
2. Connect via serial terminal or write PC script
3. Send test command:
   ```
   0xCC 0x80 0x03 0x00  0x05 0x0A 0x00  [CRC]
   ```
4. Verify response:
   ```
   0xDD 0x80 0x05 0x00  0x00 0x32 0x00 0x00 0x00  [CRC]
   ```

## Command Handler Template

Use this template for new handlers:

```c
static void CommandManager_HandleYourCommand(uint8_t *payload, uint16_t payload_size) {
    // 1. Validate payload size
    if (payload_size != EXPECTED_SIZE) {
        Communication_SendError(CMD_YOUR_COMMAND, ERROR_INVALID_PAYLOAD);
        return;
    }

    // 2. Parse payload
    // Extract parameters from payload

    // 3. Validate parameters
    // Check ranges, null pointers, etc.

    // 4. Execute command
    // Call module function

    // 5. Build response
    // Create response payload

    // 6. Send response
    // Communication_SendResponse() or Communication_SendError()
}
```

## Testing Checklist

- [ ] Unit tests pass (`ceedling test:module`)
- [ ] Code coverage > 80% (`ceedling gcov:module`)
- [ ] Builds without errors/warnings
- [ ] Flashes successfully
- [ ] Command responds correctly on hardware
- [ ] Error cases handled (invalid payload, timeout, etc.)
- [ ] CRC validated
- [ ] Documentation updated

## Common Pitfalls

### 1. Incorrect Payload Size Handling

**Problem**: Not checking payload size
```c
// Bad
uint8_t param = payload[0];  // May be out of bounds!
```

**Solution**: Always validate
```c
// Good
if (payload_size < 1) {
    Communication_SendError(opcode, ERROR_INVALID_PAYLOAD);
    return;
}
uint8_t param = payload[0];
```

### 2. Endianness Issues

**Problem**: Incorrect multi-byte parsing
```c
// Bad (big-endian)
uint16_t value = (payload[0] << 8) | payload[1];
```

**Solution**: Use little-endian
```c
// Good (little-endian, matches protocol)
uint16_t value = payload[0] | (payload[1] << 8);
```

### 3. Missing Error Responses

**Problem**: Not sending response on error
```c
// Bad
if (error) {
    return;  // PC waits forever!
}
```

**Solution**: Always respond
```c
// Good
if (error) {
    Communication_SendError(opcode, ERROR_HARDWARE);
    return;
}
```

### 4. Not Mocking HAL in Tests

**Problem**: Test fails because HAL not available
```c
// Test tries to call real HAL function
HAL_UART_Transmit(&huart3, data, size, 1000);
```

**Solution**: Mock HAL dependencies
```c
#include "mock_stm32h7xx_hal_uart.h"
// Set expectations
HAL_UART_Transmit_ExpectAndReturn(&huart3, data, size, 1000, HAL_OK);
```

## Examples

See existing commands:
- **UART Write**: `Modules/UART/` + `CommandManager/Src/command_manager.c`
- **I2C Read**: `Modules/I2C/` + `CommandManager/Src/command_manager.c`
- **GPIO Set**: `Modules/GPIO/` + `CommandManager/Src/command_manager.c`

## References

- [Architecture](../architecture/overview.md)
- [Protocol Specification](../architecture/protocol.md)
- [Testing Guide](../setup/ceedling.md)

---

For questions, consult [ARCHITECTURE.md](../ARCHITECTURE.md) or ask your mentor.
