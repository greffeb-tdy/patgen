# STM32CubeIDE Setup and Usage

This guide covers installing STM32CubeIDE and importing the PATGEN project.

## What is STM32CubeIDE?

STM32CubeIDE is an all-in-one development tool for STM32 microcontrollers featuring:
- Eclipse-based IDE
- Built-in ARM GCC compiler
- ST-LINK debugger support
- STM32CubeMX integration
- Code generation for peripherals

## Installation

### Download

1. Go to [ST STM32CubeIDE page](https://www.st.com/en/development-tools/stm32cubeide.html)
2. Click "Get Software" or "Download"
3. Create free ST account (if needed)
4. Select your operating system:
   - Windows (64-bit)
   - Linux (Debian/Ubuntu or generic)

### Install - Windows

1. Run installer (`en.st-stm32cubeide_*.exe`)
2. Accept license agreement
3. Choose installation directory (default: `C:\ST\STM32CubeIDE_*`)
4. Accept ST-LINK driver installation
5. Click Finish

### Install - Linux (Debian/Ubuntu)

```bash
# Extract archive
unzip en.st-stm32cubeide_*.zip

# Run installer
sudo sh st-stm32cubeide_*.sh

# Follow prompts, accept license
# Default install: /opt/st/stm32cubeide_*
```

### Verify Installation

Launch STM32CubeIDE. You should see:
- Workspace selection dialog
- ST splash screen
- Main IDE window

## Workspace Setup

1. On first launch, choose workspace location
   - Recommended: `~/STM32CubeIDE/workspace` (Linux)
   - Recommended: `C:\Users\YourName\STM32CubeIDE\workspace` (Windows)
2. Check "Use this as the default" if desired
3. Click "Launch"

## Importing PATGEN Project

### Method 1: Import Existing Project (Recommended)

1. **File → Import**
2. Select **General → Existing Projects into Workspace**
3. Click **Next**
4. **Select root directory**: Browse to `patgen_stm32/` folder
5. Ensure project is checked in the list
6. **Do NOT** check "Copy projects into workspace"
7. Click **Finish**

The project should appear in **Project Explorer**.

### Method 2: Open Projects from File System

1. **File → Open Projects from File System**
2. **Directory**: Browse to `patgen_stm32/` folder
3. Ensure project is selected
4. Click **Finish**

## Building the Project

### Initial Build

1. Select `patgen_stm32` project in Project Explorer
2. **Project → Build Project** (or press `Ctrl+B`)
3. Wait for build to complete (first build takes longer)
4. Check Console for output

Expected output:
```
Building target: patgen_stm32.elf
Finished building target: patgen_stm32.elf

arm-none-eabi-size patgen_stm32.elf
   text    data     bss     dec     hex filename
  xxxxx    xxxx    xxxx  xxxxxx   xxxxx patgen_stm32.elf
Finished building: default.size.stdout

Build Finished. 0 errors, 0 warnings.
```

### Build Configurations

The project has two configurations:
- **Debug**: Includes debug symbols, no optimization
- **Release**: Optimized, smaller binary

To switch:
1. Right-click project → **Build Configurations → Set Active → Debug/Release**

## Flashing and Debugging

### Prerequisites

- STM32 Nucleo-H753ZI board connected via USB
- ST-LINK drivers installed (automatic on Windows)

### Flash and Debug

1. **Run → Debug As → STM32 MCU C/C++ Application**
2. If prompted, select debug configuration (usually auto-created)
3. IDE switches to Debug perspective
4. Program halts at `main()`

Debug controls:
- **F8** (Resume): Continue execution
- **F5** (Step Into): Step into function
- **F6** (Step Over): Step over function
- **F7** (Step Return): Step out of function
- **Ctrl+F2** (Terminate): Stop debugging

### Flash Only (No Debug)

To flash without debugging:
1. **Run → Run As → STM32 MCU C/C++ Application**

## Project Configuration

### Key Files

- `.project`: Eclipse project configuration
- `.cproject`: C/C++ project settings
- `patgen_stm32.ioc`: STM32CubeMX configuration
- `STM32H753ZITX_FLASH.ld`: Linker script
- `startup_stm32h753zitx.s`: Startup code

### Include Paths

Include paths are auto-configured. To verify:
1. Right-click project → **Properties**
2. **C/C++ Build → Settings → Tool Settings**
3. **MCU GCC Compiler → Include paths**

Should include:
- `Core/Inc`
- `Modules/**/Inc`
- `Drivers/STM32H7xx_HAL_Driver/Inc`
- `Drivers/CMSIS/Device/ST/STM32H7xx/Include`
- `Drivers/CMSIS/Include`

### Compiler Optimization

To adjust optimization (Debug config):
1. Right-click project → **Properties**
2. **C/C++ Build → Settings → Tool Settings**
3. **MCU GCC Compiler → Optimization**
4. **Optimization level**: `-O0` (Debug) or `-O3` (Release)

## Using STM32CubeMX

### Modify Peripheral Configuration

1. Double-click `patgen_stm32.ioc` in Project Explorer
2. STM32CubeMX opens
3. Configure peripherals, clocks, pins
4. **Project Manager → Project → Toolchain/IDE**: Ensure "STM32CubeIDE" selected
5. **Project → Generate Code**
6. Close STM32CubeMX
7. Rebuild project in STM32CubeIDE

**Important**: User code in `/* USER CODE BEGIN */` and `/* USER CODE END */` blocks is preserved.

### Example: Enable Additional UART

1. Open `.ioc` file
2. In Pinout view, find USART3
3. Set Mode to "Asynchronous"
4. Configure baud rate in Configuration view
5. Generate code
6. Rebuild

## Troubleshooting

### Project Not Found When Importing

**Problem**: "No projects are found to import"

**Solution**:
- Ensure you're selecting the `patgen_stm32/` root directory
- Check `.project` file exists
- Try "Open Projects from File System" instead

### Build Errors: Undefined Reference

**Problem**: Linker errors about undefined references

**Solution**:
- Clean project: **Project → Clean**
- Rebuild: **Project → Build Project**
- Check all source files are included in build

### ST-LINK Not Detected

**Problem**: "No ST-LINK detected" when debugging

**Solution**:
- Check USB connection
- Install ST-LINK drivers: [STSW-LINK009](https://www.st.com/en/development-tools/stsw-link009.html)
- Try different USB port
- Update ST-LINK firmware: **Help → ST-LINK Upgrade**

### Build Takes Too Long

**Problem**: Build is very slow

**Solution**:
- Disable antivirus scanning of workspace folder
- Use SSD for workspace
- Increase Eclipse heap size: Edit `stm32cubeide.ini`, increase `-Xmx` value

### Code Completion Not Working

**Problem**: Auto-complete doesn't suggest functions

**Solution**:
- Rebuild index: Right-click project → **Index → Rebuild**
- Check include paths: **Properties → C/C++ General → Paths and Symbols**

### "Cannot Find Device" Error

**Problem**: Error when trying to flash/debug

**Solution**:
- Verify board is powered (LED on)
- Check debug configuration: **Run → Debug Configurations**
- Reset board (press black reset button)
- Try updating ST-LINK firmware

## Keyboard Shortcuts

| Action | Shortcut |
|--------|----------|
| Build Project | `Ctrl+B` |
| Clean Project | `Shift+Ctrl+C` |
| Debug | `F11` |
| Run | `Ctrl+F11` |
| Resume (Debug) | `F8` |
| Step Over | `F6` |
| Step Into | `F5` |
| Find/Replace | `Ctrl+F` |
| Go to Declaration | `F3` |
| Format Code | `Ctrl+Shift+F` |
| Comment/Uncomment | `Ctrl+/` |

## Tips and Best Practices

### Use USER CODE Sections

Always place custom code in USER CODE sections:
```c
/* USER CODE BEGIN 0 */
// Your code here - will be preserved
/* USER CODE END 0 */
```

Code outside these sections will be overwritten when regenerating from `.ioc`.

### Regular Builds

Build frequently to catch errors early:
- Use `Ctrl+B` after making changes
- Fix warnings, not just errors

### Clean Build When Switching Branches

After `git checkout`:
1. **Project → Clean**
2. **Project → Build Project**

This prevents stale object file issues.

### Backup Before CubeMX Regeneration

Before regenerating code:
1. Commit all changes: `git add . && git commit -m "Before CubeMX regen"`
2. Generate code
3. Review changes: `git diff`
4. Fix any issues in USER CODE sections

## Next Steps

- **Build and flash firmware**: [Onboarding Guide](../ONBOARDING.md#step-2-build-and-flash)
- **Modify peripherals**: [Hardware Configuration](../architecture/hardware.md)
- **Debug issues**: [Troubleshooting](../ONBOARDING.md#troubleshooting)

---

**Need Help?** Ask your mentor or consult [ST Community](https://community.st.com/).
