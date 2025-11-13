# JSON Module

## Overview

The JSON module enables the STM32 to execute automated command sequences described in JSON files sent from the PC. It parses, interprets, and injects commands dynamically into the Command Manager.

### Purpose and Role

- Enables automated test sequence execution
- Parses JSON files received from PC
- Manages command scheduling (delays, repetitions)
- Handles acknowledgment flow control
- Stores sequences in memory for later execution

### Key Capabilities

- JSON parsing and interpretation
- Command extraction and injection
- Delay management between commands (`wait_ms`)
- Repetition support (`repeat`)
- ACK/NACK flow control (`ack`)
- Chunked JSON reception for large files
- Sequence storage and retrieval

## Features

### JSON Format

Commands are described as JSON arrays with the following fields:

```json
[
  {
    "opcode": "0x01",
    "payload": "AA BB CC",
    "wait_ms": 100,
    "repeat": 2,
    "ack": 1
  },
  {
    "opcode": "0x10",
    "payload": "05",
    "repeat": 1,
    "ack": 0
  }
]
```

### Supported Fields

| Field     | Type    | Required | Default | Description                           |
|-----------|---------|----------|---------|---------------------------------------|
| opcode    | string  | Yes      | -       | Command identifier (hex format)       |
| payload   | string  | Yes      | -       | Payload data (hex bytes, space-separated) |
| wait_ms   | integer | No       | 0       | Delay before next command (ms)        |
| repeat    | integer | No       | 1       | Number of repetitions                 |
| ack       | integer | No       | 0       | Wait for ACK (1) or store response (0)|

### Chunked Reception

Large JSON files are transferred in chunks to manage RAM usage:

- **Maximum JSON size**: 8192 bytes
- **Maximum chunks**: 16
- **Chunk size**: 507 bytes
- **Maximum commands**: 50 per JSON file

### ACK Timeout

- **Default**: 500 ms
- **Range**: 100 ms to 5000 ms
- **Behavior**: Stop execution on timeout

## Architecture

### Module Design

```
+---------------------------+
| Application API           |  <- receiveJsonChunk(), loadJson(), executeJson()
+---------------------------+
| JSON Parser               |  <- String parsing and validation
+---------------------------+
| Thread Safe Adapter Layer |  <- FreeRTOS mutex for buffer protection, queues for command flow
+---------------------------+
| Command Injector          |  <- Command Manager integration
+---------------------------+
| Storage Interface         |  <- Memory module integration
+---------------------------+
```

### Component Interactions

```mermaid
graph LR
    PC[PC] <--> Comm[Communication]
    Comm <--> JSON[JSON Module]
    JSON --> CmdMgr[Command Manager]
    JSON <--> Memory[Memory Module]
    CmdMgr --> HW[Hardware Modules]
```

### FreeRTOS Integration

- **Task**: `Task_JSON`
- **Queues**:
    - `Queue_JSON_RX`: JSON data reception
    - `Queue_CMD_TX`: Command injection (to Command Manager)
- **Mutex**: Protects JSON buffer and hardware peripherals

## API Reference

### Initialization

#### `ENJsonError_t initJsonManager(void)`

Initializes the JSON module.

**Processing:**

- Clears internal buffers
- Prepares queues and mutexes

**Returns:**

- `0x00`: Success

---

### Receive Chunk

#### `ENJsonError_t receiveJsonChunk(const STJsonChunkPacket_t* pstPkt)`

Receives a JSON chunk and stores it.

**Chunk Packet Structure:**

```c
typedef struct __attribute__((packed)) {
    uint8_t ui8Opcode;
    uint16_t ui16PayloadLen;
    uint8_t ui8ChunkIndex;      // 0 to chunk_total-1
    uint8_t ui8ChunkTotal;      // Total number of chunks
    uint8_t aui8Payload[CHUNK_SIZE];  // 507 bytes
} STJsonChunkPacket_t;
```

**Processing:**

- Validates chunk index
- Copies payload to buffer
- Tracks chunks received
- Calls `loadJson()` when complete

**Returns:**

- `0x00`: Success
- `0x14`: Invalid chunk
- `0x15`: Overflow

---

### Load JSON

#### `ENJsonError_t loadJson(const uint8_t* pui8RawJson)`

Parses JSON and fills command buffer.

**Processing:**

- Parses line by line
- Extracts opcode, payload, wait_ms, repeat, ack
- Applies default values for missing fields
- Stops on malformed JSON

**Returns:**

- `0x00`: Success
- `0x10`: Parse error
- `0x11`: Invalid command

---

### Execute JSON

#### `ENJsonError_t executeJson(void)`

Executes the loaded JSON sequence.

**Processing:**

For each command:
1. Repeat `repeat` times
2. Build command structure
3. Call `CMD_ExecuteCommand()`
4. If `ack == 1`: Wait for ACK (timeout configurable)
5. If `ack == 0`: Store response in memory
6. If `wait_ms > 0`: Delay before next command

**Returns:**

- `0x00`: Success
- `0x12`: ACK timeout
- `0x16`: Execution failure

---

### Erase JSON

#### `ENJsonError_t eraseJson(void)`

Clears JSON buffer and command list.

**Processing:**

- Resets command count
- Clears buffer
- Notifies PC (optional)

**Returns:**

- `0x00`: Success

---

### Store/Load from Memory

#### `ENJsonError_t storeRawJson(const char* pcsRawJson, uint16_t ui16Length)`

Stores JSON in memory for later execution.

**Returns:**

- `0x00`: Success

#### `ENJsonError_t loadStoredRawJson(STJsonCmd_t* pastOutCmds, uint16_t* pui16OutCount)`

Loads and parses stored JSON from memory.

**Returns:**

- `0x00`: Success

---

### Read Stored Response

#### `ENJsonError_t readStoredResponse(uint8_t ui8Index)`

Reads a stored command response and sends to PC.

**Returns:**

- `0x00`: Success

## Configuration

### Command Structure

```c
typedef struct {
    uint8_t ui8Opcode;
    uint8_t aui8Payload[MAX_PAYLOAD];
    uint16_t ui16PayloadLen;
    uint32_t ui16WaitMs;
    uint8_t ui8Repeat;
    uint8_t ui8Ack;
} STJsonCmd_t;
```

### Constants

```c
#define MAX_PAYLOAD 512
#define MAX_JSON_SIZE 8192
#define MAX_JSON_CHUNKS 16
#define CHUNK_SIZE 507
#define MAX_JSON_CMDS 50
```

## Usage Examples

### Example 1: Load and Execute JSON

```c
const char* json = "[{\"opcode\":\"0x01\", \"payload\":\"AA BB\", \"wait_ms\":100, \"ack\":1}]";

ENJsonError_t result = loadJson((uint8_t*)json);

if (result == 0x00) {
    executeJson();
}
```

### Example 2: Handle JSON Chunks

```c
// Receive chunks
for (int i = 0; i < total_chunks; i++) {
    STJsonChunkPacket_t chunk = /* received from PC */;
    receiveJsonChunk(&chunk);
}

// Automatically loaded and ready to execute
executeJson();
```

### Example 3: Store JSON for Later

```c
const char* json = "[...]";
uint16_t len = strlen(json);

// Store in memory
storeRawJson(json, len);

// Later: load and execute
STJsonCmd_t cmds[MAX_JSON_CMDS];
uint16_t cmd_count;
loadStoredRawJson(cmds, &cmd_count);
```

## Error Handling

### Error Codes

| Code (Hex) | Name                   | Description                          |
|------------|------------------------|--------------------------------------|
| 0x00       | ERR_JSON_NONE          | Success                              |
| 0x10       | ERR_JSON_PARSE         | JSON malformed                       |
| 0x11       | ERR_JSON_INVALID_CMD   | Invalid opcode or payload            |
| 0x12       | ERR_JSON_TIMEOUT       | ACK not received in time             |
| 0x13       | ERR_JSON_BUFFER_FULL   | Too many commands                    |
| 0x14       | ERR_JSON_CHUNK_INVALID | Invalid chunk index/size             |
| 0x15       | ERR_JSON_CHUNK_OVERFLOW| Total size exceeds MAX_JSON_SIZE     |
| 0x16       | ERR_JSON_EXEC_FAILURE  | Command execution failed             |

### Error Handling Strategy

**Parse Error (0x10):**

- Stop parsing
- Purge buffer
- Send error message to PC

**ACK Timeout (0x12):**

- Stop sequence execution
- Send error to PC
- Do not retry automatically

**Execution Failure (0x16):**

- Stop sequence
- Log error
- Notify PC

## Testing

### Unit Test Strategy

- JSON parsing tests
- Chunk reception tests
- Command execution tests
- ACK timeout tests
- Error condition tests

### Mock Requirements

- Command Manager functions
- Memory module functions
- Communication functions

### Sample Test Cases

**Test file location:** `Tests/test_unit/test/test_json.c`

```c
#include "unity.h"
#include "json.h"
#include "mock_command_manager.h"

void test_load_json_success(void) {
    const char* json = "[{\"opcode\":\"0x01\", \"payload\":\"AA\"}]";

    ENJsonError_t result = loadJson((uint8_t*)json);

    TEST_ASSERT_EQUAL(0x00, result);
}

void test_execute_json_with_ack(void) {
    // Mock command execution
    executeCommand_ExpectAnyArgsAndReturn(ACK_response);

    ENJsonError_t result = executeJson();

    TEST_ASSERT_EQUAL(0x00, result);
}
```

## References

### Related Modules

- **[Command Manager](command_manager.md)**: Executes commands
- **[Memory Module](memory.md)**: Stores sequences and responses
- **[Communication Module](communication.md)**: Receives JSON chunks
- **[Monitoring Module](monitoring.md)**: Logs execution events

### Internal Documentation

- [Development Guide: JSON Test Sequences](../development/commands.md)
- [Communication Protocol](../architecture/protocol.md)

### Example JSON Files

**Simple UART test:**

```json
[
  {"opcode": "0x01", "payload": "48 65 6C 6C 6F", "wait_ms": 100, "ack": 1},
  {"opcode": "0x02", "payload": "", "ack": 1}
]
```

**Multi-protocol test:**

```json
[
  {"opcode": "0x01", "payload": "AA BB", "wait_ms": 50, "repeat": 3, "ack": 0},
  {"opcode": "0x03", "payload": "50 00 01", "wait_ms": 100, "ack": 1},
  {"opcode": "0x05", "payload": "FF 00", "ack": 1}
]
```
