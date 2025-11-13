# Onboarding Guide - New Developer

Welcome to the PATGEN project! This comprehensive guide will help you set up your development environment and get started contributing to the project.

## Table of Contents

- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Step 1: Environment Setup](#step-1-environment-setup)
- [Step 2: Build and Flash](#step-2-build-and-flash)
- [Step 3: Documentation](#step-3-documentation)
- [Step 4: Git Workflow](#step-4-git-workflow)
- [Step 5: Communication and Collaboration](#step-5-communication-and-collaboration)
- [Next Steps](#next-steps)
- [Troubleshooting](#troubleshooting)

## Overview

PATGEN is a pattern generator for STM32 platforms that validates embedded firmware and hardware via USB CDC communication. This onboarding guide will take you through:

- Setting up your development environment
- Building and flashing the firmware
- Understanding the project architecture
- Learning the development workflow
- Connecting with the team

**Estimated Time**: 2-4 hours (depending on internet speed and prior experience)

## Prerequisites

### Required Knowledge

- Basic C programming
- Familiarity with embedded systems concepts
- Basic Git usage
- Command-line interface experience

### System Requirements

- **Operating System**: Windows 11 or Linux
- **RAM**: Minimum 8 GB (16 GB recommended)
- **Disk Space**: At least 5 GB free
- **USB Port**: For connecting to STM32 Nucleo board

### Hardware

- **STM32 Nucleo-H753ZI board** (provided by team)
- **USB cable** (Type-A to Mini-B)

## Step 1: Environment Setup

### 1.1 Install Git

If you don't have Git installed:

**Windows**:
```bash
# Download from: https://git-scm.com/download/win
# Or using winget:
winget install Git.Git
```

**Linux (Debian/Ubuntu)**:
```bash
sudo apt-get update
sudo apt-get install git
```

Verify installation:
```bash
git --version
```

### 1.2 Clone the Repository

```bash
git clone git@versioning.advans-group.com:elsys-design/patgen_stm32/patgen_stm32.git
cd patgen_stm32
```

> **Note**: Ensure you have SSH keys set up in GitLab. If not, see [GitLab SSH Documentation](https://docs.gitlab.com/ee/ssh/).

### 1.3 Install STM32CubeIDE

STM32CubeIDE is the primary development environment for the firmware.

1. **Download**:
   - Go to: [STM32CubeIDE Download Page](https://www.st.com/en/development-tools/stm32cubeide.html)
   - Select your operating system
   - Create an ST account if needed (free)
   - Download the latest version (1.19.0 or newer)

2. **Install**:
   - **Windows**: Run the installer, follow prompts, accept defaults
   - **Linux**: Extract archive, run `st-stm32cubeide_*.sh`

3. **Verify Installation**:
   - Launch STM32CubeIDE
   - Create a workspace (e.g., `~/STM32CubeIDE/workspace`)

**Detailed setup**: See [STM32CubeIDE Setup Guide](setup/stm32cubeide.md)

### 1.4 Install Python and Pre-commit

Pre-commit hooks ensure code quality and formatting.

**Windows**:
```bash
# Download from: https://www.python.org/downloads/
# Or using winget:
winget install Python.Python.3.11

# Install pre-commit:
pip install pre-commit
```

**Linux**:
```bash
# Python is usually pre-installed, or:
sudo apt-get install python3 python3-pip  # Debian/Ubuntu
brew install python3  # macOS

# Install pre-commit:
pip3 install pre-commit
```

Verify:
```bash
python3 --version
pre-commit --version
```

### 1.5 Install Ruby and Ceedling (For Unit Tests)

Ceedling is used for unit testing on the host PC.

**Windows**:
```bash
# Download Ruby installer from: https://rubyinstaller.org/
# Download Ruby+Devkit (3.0 or newer)
# Install, check "Add Ruby to PATH"

# Install Ceedling:
gem install ceedling
```

**Linux**:
```bash
sudo apt-get install ruby-full
gem install ceedling
```

Verify:
```bash
ruby --version
ceedling version
```

**Detailed setup**: See [Ceedling Setup Guide](setup/ceedling.md)

### 1.6 Install Pre-commit Hooks

This ensures code is auto-formatted before commits:

```bash
cd patgen_stm32
pre-commit install
```

Test the hooks:
```bash
pre-commit run --all-files
```

**Detailed setup**: See [Pre-commit Setup Guide](setup/pre-commit.md)

## Step 2: Build and Flash

### 2.1 Import Project into STM32CubeIDE

1. Launch STM32CubeIDE
2. **File → Import**
3. Select **General → Existing Projects into Workspace**
4. Click **Next**
5. **Select root directory**: Browse to `patgen_stm32/` folder
6. Ensure the project is checked in the projects list
7. Click **Finish**

The project should now appear in the Project Explorer.

### 2.2 Build the Firmware

1. Select the `patgen_stm32` project in Project Explorer
2. Click the **Build** button (hammer icon) in the toolbar
   - Or: **Project → Build Project**
   - Or: Press `Ctrl+B` (Windows/Linux) or `Cmd+B` (macOS)

The build output will appear in the Console tab. Look for:
```
Build Finished. 0 errors, 0 warnings.
```

### 2.3 Connect the Target Board

1. Connect the STM32 Nucleo-H753ZI board to your PC via USB
2. The board should enumerate as a mass storage device and a virtual COM port
3. Wait for drivers to install (Windows may require ST-LINK drivers)

**Verify connection**:
- **Windows**: Check Device Manager → "STMicroelectronics STLink Virtual COM Port"
- **Linux**: Run `lsusb` and look for "STMicroelectronics ST-LINK"

### 2.4 Flash and Debug

1. In STM32CubeIDE, click **Run → Debug As → STM32 MCU Application**
2. If prompted, select the default debug configuration
3. The firmware will be flashed and the debugger will start
4. Click **Resume** (F8) to let the firmware run

### 2.5 Verify Firmware is Running

Check that the firmware is running correctly:

- **LED Heartbeat**: The Nucleo board should have a blinking LED (if configured)
- **Serial Port**: Connect to the virtual COM port (115200 baud, 8N1)
  - Use PuTTY, Tera Term, or any serial terminal
  - You should see log messages (if UART logging is enabled)

## Step 3: Documentation

### 3.1 Read Core Documentation

**Priority 1 (Essential)**:
- [ ] [ARCHITECTURE.md](ARCHITECTURE.md) - Understand the system architecture and modules

**Priority 2 (Recommended)**:
- [ ] [Communication Protocol](architecture/protocol.md) - USB CDC protocol details
- [ ] [Hardware Platform](architecture/hardware.md) - STM32H753ZI configuration
- [ ] [Adding Commands](development/commands.md) - How to add new commands

**Priority 3 (As Needed)**:
- [ ] [HANDOVER_TEMPLATE.md](HANDOVER_TEMPLATE.md) - Documentation template for your work
- [ ] [CI/CD Pipeline](cicd/pipeline.md) - GitLab CI/CD documentation

### 3.2 Explore the Code Structure

Familiarize yourself with the directory structure:

```
patgen_stm32/
├── Core/           # Entry point, system init, app_config.h
├── Modules/        # Functional modules (UART, SPI, I2C, etc.)
├── Drivers/        # STM32 HAL (DO NOT MODIFY)
├── Utils/          # Utility functions (CRC, logging)
├── Tests/          # Unit tests
└── docs/           # MkDocs documentation
```

**Key files to know**:
- `Core/Src/main.c` - Main entry point
- `Core/Inc/app_config.h` - Global configuration
- `Modules/Communication/` - USB CDC interface
- `Modules/CommandManager/` - Command routing

### 3.3 Run Unit Tests

Test that your environment is set up correctly:

```bash
cd Tests/test_unit
ceedling test:all
```

You should see output indicating tests pass:
```
--------------------
OVERALL TEST SUMMARY
--------------------
TESTED:  X
PASSED:  X
FAILED:  0
IGNORED: 0
```

## Step 4: Git Workflow

### 4.1 Create Your Personal Branch

Create a feature branch to work on:

```bash
git checkout -b feature/<your-name>/onboarding-practice
```

Example: `feature/john/onboarding-practice`

### 4.2 Make a Test Change

1. Open `docs/CONTRIBUTORS.md`
2. Add your information to the contributors list
3. Save the file

### 4.3 Commit Your Change

```bash
git add docs/CONTRIBUTORS.md
git commit -m "docs: Add <your name> to CONTRIBUTORS.md"
```

The pre-commit hooks will run automatically. If any checks fail, fix the issues and commit again.

### 4.4 Push Your Branch

```bash
git push -u origin feature/<your-name>/onboarding-practice
```

### 4.5 Create a Merge Request

1. Go to the project in GitLab
2. Navigate to **Merge Requests**
3. Click **New Merge Request**
4. Select your branch as the source
5. Select `main` as the target
6. Fill in the MR template
7. Assign to your mentor/reviewer
8. Click **Create Merge Request**

### 4.6 Follow Best Practices

- **Always link MRs to issues**: Use "Closes #123" in MR description
- **Use the MR template**: GitLab will automatically apply the template when creating a merge request
- **Keep commits atomic**: One logical change per commit
- **Write clear commit messages**: Use conventional commit format
  - `feat:` for new features
  - `fix:` for bug fixes
  - `docs:` for documentation changes
  - `refactor:` for code refactoring
  - `test:` for test changes

## Step 5: Communication and Collaboration

### 5.1 Add Yourself to Contributors

If you haven't already:
1. Edit [CONTRIBUTORS.md](CONTRIBUTORS.md)
2. Add your name, email, role, and areas of responsibility
3. Create a merge request

### 5.2 Join Communication Channels

- [ ] Join the internal chat channel (ask your mentor for the link)
- [ ] Enable GitLab notifications for the project
- [ ] Subscribe to relevant labels in GitLab issues

### 5.3 Understand the Team Workflow

- **Issues**: All work starts with a GitLab issue
- **Merge Requests**: All code changes go through MRs
- **Code Review**: At least one approval required before merge
- **CI Pipeline**: Must pass lint, tests (when added), and build checks
- **Handover**: Document your work using the handover template

### 5.4 Get Access and Permissions

Verify you have access to:
- [ ] GitLab repository (read/write)
- [ ] CI/CD pipeline variables (if needed)
- [ ] Wiki editing permissions
- [ ] Internal documentation (if separate)

## Next Steps

### Your First Task

Once you've completed the onboarding:

1. **Pick a "good first issue"**:
   - Look for issues with the `good first issue` label in GitLab
   - Discuss with your mentor to find a suitable task

2. **Implement the task**:
   - Create a feature branch
   - Make your changes
   - Write unit tests (if applicable)
   - Update documentation

3. **Submit your work**:
   - Create a merge request
   - Link to the original issue
   - Request review from your mentor

### Learning Resources

**STM32 Resources**:
- [STM32H7 Reference Manual](https://www.st.com/resource/en/reference_manual/dm00176879.pdf)
- [STM32H753ZI Datasheet](https://www.st.com/resource/en/datasheet/stm32h753zi.pdf)
- [STM32CubeIDE User Guide](https://www.st.com/resource/en/user_manual/dm00629856.pdf)

**Testing**:
- [Unity Testing Framework](http://www.throwtheswitch.org/unity)
- [CMock Mocking Framework](http://www.throwtheswitch.org/cmock)
- [Ceedling Build System](http://www.throwtheswitch.org/ceedling)

**Git**:
- [Atlassian Git Tutorials](https://www.atlassian.com/git/tutorials)
- [Conventional Commits](https://www.conventionalcommits.org/)

## Troubleshooting

### STM32CubeIDE Issues

**Problem**: "Project not found" when importing
- **Solution**: Ensure you're selecting the `patgen_stm32/` root directory
- **Solution**: Check that `.project` and `.cproject` files exist

**Problem**: Build errors about missing headers
- **Solution**: Right-click project → **Properties** → **C/C++ Build** → **Settings** → Verify include paths
- **Solution**: Clean and rebuild: **Project → Clean**

**Problem**: "ST-LINK not found" when debugging
- **Solution**: Install ST-LINK drivers from [ST website](https://www.st.com/en/development-tools/stsw-link009.html)
- **Solution**: Check USB connection and try a different USB port
- **Solution**: Verify board is powered (LED should be on)

### Ceedling/Ruby Issues

**Problem**: "gem: command not found"
- **Solution**: Ensure Ruby is installed and in PATH
- **Solution**: Restart terminal after installing Ruby

**Problem**: Ceedling tests fail to build
- **Solution**: Run `ceedling clean` then `ceedling test:all`
- **Solution**: Verify `Tests/test_unit/project.yml` paths are correct

**Problem**: GCC not found when running tests
- **Solution**: Install GCC: `sudo apt-get install build-essential` (Linux)
- **Solution**: On Windows, ensure MinGW or Cygwin is installed

### Pre-commit Hooks Issues

**Problem**: Pre-commit hook fails with "command not found"
- **Solution**: Ensure `pre-commit` is installed: `pip install pre-commit`
- **Solution**: Re-run `pre-commit install` in the repository

**Problem**: Clang-format errors
- **Solution**: Pre-commit will auto-download clang-format v16
- **Solution**: Wait for download to complete, then commit again

**Problem**: Hooks seem to not be running
- **Solution**: Check `.git/hooks/pre-commit` exists and is executable
- **Solution**: Run `pre-commit install --install-hooks`

### Git/GitLab Issues

**Problem**: Permission denied when cloning
- **Solution**: Ensure SSH keys are added to GitLab account
- **Solution**: Verify SSH connection: `ssh -T git@versioning.advans-group.com`

**Problem**: Cannot push to remote
- **Solution**: Ensure you have write access to the repository
- **Solution**: Check if branch is protected (main/develop usually are)

## Handover Deliverables

When you leave the project or complete a significant task, provide:

- [ ] `HANDOVER_<your-name>.md` file (use [HANDOVER_TEMPLATE.md](HANDOVER_TEMPLATE.md))
- [ ] All GitLab issues assigned to you are closed or reassigned
- [ ] All merge requests are merged or handed over
- [ ] Code is documented and tested
- [ ] Any local notes or documentation shared with the team

## Checklist: Onboarding Complete

Use this checklist to track your progress:

### Environment Setup
- [ ] Git installed and configured
- [ ] Repository cloned
- [ ] STM32CubeIDE installed
- [ ] Python and pre-commit installed
- [ ] Ruby and Ceedling installed
- [ ] Pre-commit hooks installed

### Build and Flash
- [ ] Project imported into STM32CubeIDE
- [ ] Firmware builds successfully
- [ ] Board connected and recognized
- [ ] Firmware flashed and running
- [ ] Verified firmware operation (LED/UART)

### Documentation
- [ ] Read ARCHITECTURE.md
- [ ] Read README.md
- [ ] Read Tests/test_unit/README.md
- [ ] Explored code structure
- [ ] Ran unit tests successfully

### Git Workflow
- [ ] Created personal feature branch
- [ ] Made test commit
- [ ] Pushed to GitLab
- [ ] Created merge request
- [ ] Understand MR review process

### Communication
- [ ] Added to CONTRIBUTORS.md
- [ ] Joined internal chat channel
- [ ] GitLab notifications enabled
- [ ] Met with mentor/team lead

### Next Steps
- [ ] Assigned first task
- [ ] Ready to contribute!

---

**Congratulations!** You've completed the onboarding process. Welcome to the PATGEN team!

If you have any questions, don't hesitate to reach out to your mentor or the team.

**Last Updated**: 2025-10-31
