# Core Folder

This folder contains the main entry point and system configuration files for the STM32 firmware.

## Main Files
- **main.c**: Main function and general initialization.
- **system_stm32h7xx.c**: System clock configuration.
- **startup_stm32h753zitx.s**: Startup file for STM32H753ZITx.
- **stm32h7xx_it.c/.h**: Interrupt handlers.
- **syscalls.c**: System call redirection (if needed).
- **app_config.h**: Global project configuration (macros, flags, constants).

Refer to this README for details on each file's role in the firmware startup and configuration.
