# Hardware Platform

Hardware specification for the PATGEN STM32 target board.

## Target Board

**STM32 Nucleo-H753ZI**

- **Microcontroller**: STM32H753ZIT6
- **Core**: ARM Cortex-M7
- **Frequency**: Up to 480 MHz
- **Flash**: 2 MB
- **RAM**: 1 MB (including 128 KB DTCM, 512 KB ITCM)
- **Package**: LQFP144

## Peripherals Used (minimal config)

| Peripheral | Use | Configuration |
|------------|-----|---------------|
| USB OTG FS | CDC Virtual COM | Full Speed (12 Mbps) |
| USART1 | Serial communication | 9600-115200 bps, 8N1 |
| USART3 | Virtual Com Port (BSP) | 9600-115200 bps, 8N1 |
| I2C1 | I2C master | Standard (100 kHz) / Fast (400 kHz) |
| SPI1 | SPI master/slave | Up to 60 MHz |
| CAN1/CAN2 | CAN bus | 125 kbps - 1 Mbps |
| GPIO | Digital I/O | Multiple pins configurable |

## Pin Mapping (minimal config, can be remapped)

### USB CDC
- **DP**: PA12
- **DM**: PA11

### USART1
- **TX**: PA9
- **RX**: PB15

### USART3 (VCP)
- **TX**: PD8
- **RX**: PD9

### I2C1
- **SCL**: PB8
- **SDA**: PB9

### SPI1
- **SCK**: PA5
- **MISO**: PA6
- **MOSI**: PA7
- **NSS**: PA4

### CAN1
- **TX**: PD1
- **RX**: PD0

## Clock Configuration

- **System Clock**: 480 MHz
- **AHB**: 240 MHz
- **APB1**: 120 MHz
- **APB2**: 120 MHz

## Memory Map

| Region | Start | Size | Purpose |
|--------|-------|------|---------|
| Flash | 0x08000000 | 2 MB | Program code |
| DTCM RAM | 0x20000000 | 128 KB | Fast data |
| SRAM1 | 0x24000000 | 128 KB | General purpose |
| SRAM2 | 0x24020000 | 128 KB | General purpose |
| SRAM3 | 0x24040000 | 32 KB | General purpose |
| SRAM4 | 0x24048000 | 64 KB | General purpose |

## Power Supply

- **VDD**: 3.3V (from ST-LINK or external)
- **USB VBUS**: 5V
- **Current**: ~150 mA typical

## Debug Interface

**ST-LINK/V2-1**:
- Integrated on Nucleo board
- SWD debug interface
- Virtual COM port
- Drag-and-drop programming

## External Connections

Available connectors:
- **CN7/CN8/CN9/CN10**: Arduino Uno V3 headers
- **CN11/CN12**: ST Morpho headers (additional pins)
- **USB micro-B**: ST-LINK
- **USB micro-B**: User USB (OTG FS)

## Typical Use Cases

### UART Test
Connect UART device to PA9 (TX) and PB15 (RX).

### I2C Sensor
Connect I2C sensor to PB8 (SCL) and PB9 (SDA).

### SPI Device
Connect SPI device to PA5 (SCK), PA6 (MISO), PA7 (MOSI), PA4 (NSS).

## References

- [STM32H753ZI Datasheet](https://www.st.com/resource/en/datasheet/stm32h753zi.pdf)
- [Nucleo-H753ZI User Manual](https://www.st.com/resource/en/user_manual/dm00499171.pdf)
- [STM32H7 Reference Manual](https://www.st.com/resource/en/reference_manual/dm00176879.pdf)
