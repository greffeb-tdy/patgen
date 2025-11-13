
# 1. Unit Tests on PC

## 1.1 Definition and Role of Unit Tests

Unit tests are essential in software development to ensure that each part of the code functions correctly in isolation. Their benefits include:

* Testing the functionality of each function under normal conditions and error cases. These tests are hardware-agnostic and help detect implementation bugs before integrating the code.
* Improving the overall quality of the software.
* Facilitating maintenance and updates by ensuring changes do not introduce regressions.
* Providing an initial measure of code coverage, which will be further complemented and validated by integration test coverage.

---

## 1.2 Tools and Environments Used

This section explains the process of writing, executing, and analyzing unit tests using **Ceedling**, a framework for unit testing in C.

### 1.2.1 Ceedling

Ceedling is a framework for managing and executing unit tests efficiently (version 1.0.0). It integrates three main tools:

* **Unity**: A lightweight unit testing framework for writing tests to validate function behavior.
* **CMock**: A tool to simulate (mock) external dependencies such as hardware interactions or library functions.
* **GCov**: A code coverage tool that measures which parts of the code are tested and identifies sections not covered by tests.

### 1.2.2 Environment

* Compatible operating system: Linux, Windows, or macOS.
* Terminal/Command line interface.

**Source Code Location**: `Modules`
**Test Files Location**: `Tests/test_unit/test`

---

## 1.3 Executing Unit Tests

### 1.3.1 Test Locations

All test files are located in the following directory:

```

Tests/test_unit/test

````

### 1.3.2 Running Tests Without GCov

#### 1.3.2.1 Running All Tests (Without Coverage)

```bash
ceedling test:all
````

To run a specific test:

```bash
ceedling test:<test_name>
```

#### 1.3.2.2 Running Tests With Coverage

Replace `test:` with `gcov:` in the commands above.
After execution, an HTML report is generated automatically.

---

## 1.4 Exploiting Test Results

Ceedling creates a `build` subdirectory inside `Tests/test_unit/` to store test results, including the HTML report:

```
artifacts/gcov/GcovCoverageResults.html
```
---

## 1.5 Example: Basic Unit Test with Unity

### 1.5.1 Function to Test

`Modules/math_utils.c`:

```c
#include "math_utils.h"

int add(int a, int b) {
    return a + b;
}
```

Header `math_utils.h`:

```c
#ifndef MATH_UTILS_H
#define MATH_UTILS_H

int add(int a, int b);

#endif
```

### 1.5.2 Unit Test File

```c
#include "unity.h"
#include "math_utils.h"

void setUp(void) {}
void tearDown(void) {}

void test_add_positive_numbers(void) {
    TEST_ASSERT_EQUAL(5, add(2, 3));
}

void test_add_negative_numbers(void) {
    TEST_ASSERT_EQUAL(-5, add(-2, -3));
}
```

### 1.5.3 Running the Test

```bash
ceedling test:test_math_utils
```

**Terminal Output Example:**

```
Test 'test_math_utils.c'
-----------------------
test_add_positive_numbers: PASS
test_add_negative_numbers: PASS

-----------------------
2 Tests 0 Failures 0 Ignored
```

### 1.5.4 Running With Coverage

```bash
ceedling gcov:test_math_utils
```

HTML report location:

```
Tests_BSP/build/artifacts/gcov/GcovCoverageResults.html
```

**Coverage Table Example:**

| Metric    | Covered / Total | Coverage % |
| --------- | --------------- | ---------- |
| Lines     | 4 / 4           | 100%       |
| Functions | 1 / 1           | 100%       |
| Branches  | 0 / 0           | N/A        |

---

## 1.6 Example: Unit Test with CMock

### 1.6.1 Scenario

`led_controller.c` depends on hardware GPIO:

```c
#include "led_controller.h"
#include "gpio.h"

void turn_on_led(void) {
    gpio_set_high(LED_PIN);
}

void turn_off_led(void) {
    gpio_set_low(LED_PIN);
}
```

Header `led_controller.h`:

```c
#ifndef LED_CONTROLLER_H
#define LED_CONTROLLER_H

void turn_on_led(void);
void turn_off_led(void);

#endif
```

`gpio.h` (hardware interface to mock):

```c
#ifndef GPIO_H
#define GPIO_H

#define LED_PIN 13

void gpio_set_high(int pin);
void gpio_set_low(int pin);

#endif
```

### 1.6.2 Unit Test File Using CMock

`Tests_BSP/tst_unit/tst_src/test_led_controller.c`:

```c
#include "unity.h"
#include "cmock.h"
#include "led_controller.h"
#include "mock_gpio.h"

void setUp(void) {}
void tearDown(void) {}

void test_turn_on_led_calls_gpio_set_high(void) {
    gpio_set_high_Expect(LED_PIN);
    turn_on_led();
}

void test_turn_off_led_calls_gpio_set_low(void) {
    gpio_set_low_Expect(LED_PIN);
    turn_off_led();
}
```

### 1.6.3 Running the Test

```bash
ceedling test:test_led_controller
```

**Terminal Output Example:**

```
Test 'test_led_controller.c'
----------------------------
test_turn_on_led_calls_gpio_set_high: PASS
test_turn_off_led_calls_gpio_set_low: PASS

----------------------------
2 Tests 0 Failures 0 Ignored
```

### 1.6.4 Running With Coverage

```bash
ceedling gcov:test_led_controller
```

HTML report location:

```
Tests_BSP/build/artifacts/gcov/GcovCoverageResults.html
```

**Coverage Table Example:**

| Metric    | Covered / Total | Coverage % |
| --------- | --------------- | ---------- |
| Lines     | 6 / 6           | 100%       |
| Functions | 2 / 2           | 100%       |
| Branches  | 0 / 0           | N/A        |


## 1.7 References and Installation Documentation

For installing and configuring the tools used in unit testing, refer to the official documentation:

### 1.7.1 Ceedling

- **Documentation & Installation Guide**: [Ceedling Official Docs](http://www.throwtheswitch.org/ceedling)
- **Installation via Ruby Gem**:

```bash
gem install ceedling
````

* Verify installation:

```bash
ceedling version
```

### 1.7.2 Unity (Unit Testing Framework)

* **Documentation**: [Unity Documentation](http://www.throwtheswitch.org/unity)
* Unity is automatically included when installing Ceedling, no separate installation needed.

### 1.7.3 CMock (Mocking Framework)

* **Documentation**: [CMock Documentation](http://www.throwtheswitch.org/cmock)
* CMock is also included with Ceedling. It auto-generates mock files from header files for testing hardware-dependent modules.

### 1.7.4 GCov (Code Coverage)

* **Documentation**: [GCov Manual](https://gcc.gnu.org/onlinedocs/gcc/Gcov.html)
* Included with GCC. Ensure GCC is installed and accessible in your system PATH.
* HTML reports for coverage are generated automatically by Ceedling when using `gcov:` prefix.

### 1.7.5 Additional Resources

* **Ceedling GitHub Repository**: [https://github.com/ThrowTheSwitch/Ceedling](https://github.com/ThrowTheSwitch/Ceedling)

## 1.8 Notes on Testing Scope

> **Note:** In this project, unit tests are performed **only on high-level modules**, specifically:
>
> * Module **COMMUNICATION**
> * Module **COMMAND MANAGER**
> * Module **FLASHING**
> * Module **SYSTEM MONITORING**
> * Module **MEMORY**
> * Module **FILE MANAGER JSON**
>
> Low-level drivers or hardware-specific modules are **not directly tested** with unit tests.
> Their behavior is verified indirectly through the tests of high-level modules that use them.
> For hardware-dependent code, **CMock** is used to simulate the hardware interface, allowing tests to remain platform-independent.

This approach ensures that:

* High-level logic is verified independently of hardware.
* Tests remain fast and deterministic.
* Hardware-specific behavior is mocked and validated without needing physical devices.
