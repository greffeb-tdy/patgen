# Monitoring Module

## Overview

The Monitoring module provides centralized event logging and diagnostics for the entire firmware. It collects events from all modules, formats them, and transmits logs to the PC for analysis and debugging.

### Purpose and Role

- Centralizes system-wide event logging
- Facilitates diagnostic and troubleshooting
- Detects anomalies and tracks execution flow
- Provides runtime statistics and performance metrics

### Key Capabilities

- Multi-source event collection (all modules)
- Multiple event types: commands, errors, logs, statistics
- Buffered logging with circular buffer
- Selective transmission to PC
- Configurable log levels and frequency

## Features

### Event Types

| Type       | ID | Description                                  |
|------------|----|----------------------------------------------|
| Command    | 0  | Command execution status                     |
| Error      | 1  | Error events from any module                 |
| Log        | 2  | User/system log messages                     |
| Statistics | 3  | Performance counters and metrics             |

### Log Levels

- **Info**: General information messages
- **Warning**: Warning conditions that don't stop execution
- **Error**: Error conditions requiring attention

### Buffer Management

- **Circular buffer**: Prevents memory overflow
- **Configurable size**: 64 to 1024 events
- **Purge on full**: Oldest events overwritten
- **Transmission frequency**: 0.1 Hz to 10 Hz

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- logMonitoringEvent(), sendMonitoringToPc(), resetMonitoringStats()
+---------------------------+
| Event Buffer              |  <- Circular buffer for event storage
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS mutex for buffer protection, queue for transmission
+---------------------------+
| Formatter                 |  <- Event formatting for transmission
+---------------------------+
| Communication             |  <- Sends logs to PC
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    AllModules[All Modules] --> Monitor[Monitoring Module]
    Monitor <--> Buffer[Internal Buffer]
    Monitor --> Comm[Communication]
    Comm --> PC[PC]
```

### FreeRTOS Integration

- **Task**: `Task_MONITOR`
- **Queue**: `Queue_MONITOR_TX` for PC transmission
- **Synchronization**:
    - **Mutex**: Protects buffer access

## API Reference

### Log Event

#### `ENMonitoringError_t logMonitoringEvent(const STMonitoringEvent_t* pstEvent)`

Logs an event to the monitoring buffer.

**Event Structure:**

```c
typedef struct {
    uint8_t ui8EventType;      // 0=command, 1=error, 2=log, 3=statistics
    uint8_t ui8SourceBlock;    // Module ID (UART, SPI, etc.)
    uint8_t ui8StatusCode;     // Status or error code
    uint32_t ui32Timestamp;    // System timestamp
    char acMessage[64];        // Optional text message
} STMonitoringEvent_t;
```

**Processing:**

- Validates event format
- Adds to circular buffer
- Purges oldest if full

**Returns:**

- `0x00`: Success
- `0x30`: Buffer full
- `0x31`: Invalid format

---

### Send to PC

#### `ENMonitoringError_t sendMonitoringToPc(void)`

Transmits buffered logs to the PC via Communication module.

**Processing:**

- Reads events from buffer
- Formats for transmission
- Sends via Communication module
- Clears transmitted events

**Returns:**

- `0x00`: Success

---

### Reset Statistics

#### `ENMonitoringError_t resetMonitoringStats(void)`

Resets internal counters and statistics.

**Processing:**

- Clears event counters
- Resets success/failure rates
- Prepares for new session

**Returns:**

- `0x00`: Success

## Configuration

### Configuration Parameters

| Parameter         | Default Value        | Range                |
|-------------------|----------------------|----------------------|
| buffer_size       | 256 events           | 64-1024 events       |
| log_level         | info, warning, error | N/A                  |
| send_frequency    | 1 Hz                 | 0.1-10 Hz            |

### Event Output Types

| Output Type         | Content                         | Destination           |
|---------------------|---------------------------------|-----------------------|
| Command Event       | Type, status, timestamp         | PC via Communication  |
| Error Event         | Type, block, error code, time   | PC via Communication  |
| User Log            | Message, level, timestamp       | PC or console         |
| Statistics          | Counters, rates, retries        | PC via Communication  |

## Usage Examples

### Example 1: Log Command Execution

```c
STMonitoringEvent_t event = {
    .ui8EventType = 0,          // Command
    .ui8SourceBlock = MODULE_UART,
    .ui8StatusCode = 0x00,      // Success
    .ui32Timestamp = HAL_GetTick(),
    .acMessage = "UART write completed"
};

logMonitoringEvent(&event);
```

### Example 2: Log Error

```c
STMonitoringEvent_t error = {
    .ui8EventType = 1,          // Error
    .ui8SourceBlock = MODULE_I2C,
    .ui8StatusCode = 0x09,      // NACK error
    .ui32Timestamp = HAL_GetTick(),
    .acMessage = "I2C slave not responding"
};

logMonitoringEvent(&error);
```

### Example 3: Send Logs to PC

```c
// Periodically in monitoring task
vTaskDelay(pdMS_TO_TICKS(1000));  // 1 Hz
sendMonitoringToPc();
```

## Error Handling

### Error Codes

| Code (Hex) | Name                     | Description               |
|------------|--------------------------|---------------------------|
| 0x00       | ERR_MONITOR_NONE         | Success                   |
| 0x30       | ERR_MONITOR_BUFFER_FULL  | Circular buffer full      |
| 0x31       | ERR_MONITOR_INVALID      | Invalid event format      |

### Error Handling Strategy

**Buffer Full (0x30):**

- Oldest events purged automatically
- Log overflow event to PC
- Consider increasing buffer size

**Invalid Format (0x31):**

- Reject malformed event
- Log rejection for debugging

## Testing

### Unit Test Strategy

- Event logging tests
- Buffer management tests
- Transmission tests
- Statistics tracking tests

### Mock Requirements

- Communication module functions
- FreeRTOS queue functions

### Sample Test Cases

**Test file location:** `Tests/test_unit/test/test_monitoring.c`

```c
#include "unity.h"
#include "monitoring.h"

void test_log_event_success(void) {
    STMonitoringEvent_t event = {
        .ui8EventType = 0,
        .ui8SourceBlock = MODULE_UART,
        .ui8StatusCode = 0x00,
        .ui32Timestamp = 1000,
        .acMessage = "Test event"
    };

    ENMonitoringError_t result = logMonitoringEvent(&event);
    TEST_ASSERT_EQUAL(0x00, result);
}
```

## References

### Related Modules

- **[Communication Module](communication.md)**: Transmits logs to PC
- **[Command Manager](command_manager.md)**: Sends command events
- **[All Hardware Modules](uart.md)**: Source of events

### Opcodes

| Opcode | Command            | Description                    |
|--------|--------------------|--------------------------------|
| 0x0F   | CMD_MONITOR_RESET  | Reset monitoring statistics    |
| 0x10   | CMD_MONITOR_SEND   | Send logs to PC                |

### Source Block IDs

| ID | Module           |
|----|------------------|
| 1  | UART             |
| 2  | I2C              |
| 3  | SPI              |
| 4  | CAN              |
| 5  | GPIO             |
| 6  | Flashing         |
| 7  | Memory           |
| 8  | Communication    |
| 9  | JSON             |
