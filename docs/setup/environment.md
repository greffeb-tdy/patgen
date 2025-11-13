# Development Environment Setup

This guide covers setting up your complete development environment for PATGEN across different operating systems.

## Prerequisites

- **Operating System**: Windows 11, Linux (Ubuntu 20.04+)
- **RAM**: Minimum 8 GB (16 GB recommended)
- **Disk Space**: At least 5 GB free
- **Internet Connection**: Required for downloading tools and dependencies

## Quick Setup Checklist

- [ ] Git installed
- [ ] STM32CubeIDE installed
- [ ] Python 3.8+ and pip installed
- [ ] Pre-commit installed
- [ ] Ruby 3.0+ installed (for tests)
- [ ] Ceedling installed (for tests)
- [ ] Repository cloned
- [ ] Pre-commit hooks installed

## Step-by-Step Setup

### 1. Install Git

Git is required for version control.

#### Windows

**Option A: Official Installer**
1. Download from [https://git-scm.com/download/win](https://git-scm.com/download/win)
2. Run the installer
3. Use recommended settings (Git Bash, default editor)
4. **Important**: Check "Git from the command line and also from 3rd-party software"

**Option B: Using Windows Package Manager**
```powershell
winget install Git.Git
```

#### Linux (Debian/Ubuntu)

```bash
sudo apt-get update
sudo apt-get install git
```

#### Verify Installation

```bash
git --version
# Should output: git version 2.x.x
```

#### Configure Git

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

---

### 2. Clone the Repository

**Prerequisites**: SSH key added to GitLab account.

To add SSH key:
```bash
# Generate SSH key (if you don't have one)
ssh-keygen -t ed25519 -C "your.email@example.com"

# Copy public key
cat ~/.ssh/id_ed25519.pub
# Paste into GitLab: Settings > SSH Keys
```

**Clone the repository**:
```bash
git clone git@versioning.advans-group.com:elsys-design/patgen_stm32/patgen_stm32.git
cd patgen_stm32
```

---

### 3. Install Python and pip

Python is required for pre-commit hooks and scripts.

#### Windows

**Option A: Official Installer**
1. Download from [https://www.python.org/downloads/](https://www.python.org/downloads/)
2. Run installer
3. **Important**: Check "Add Python to PATH"
4. Click "Install Now"

**Option B: Using Windows Package Manager**
```powershell
winget install Python.Python.3.11
```

#### Linux (Debian/Ubuntu)

```bash
sudo apt-get install python3 python3-pip python3-venv
```

#### Verify Installation

```bash
python3 --version
# Should output: Python 3.8.x or higher

pip3 --version
# Should output: pip 20.x.x or higher
```

---

### 4. Install Pre-commit

Pre-commit ensures code quality and formatting before commits.

```bash
pip3 install pre-commit
```

On Windows with Python from python.org:
```powershell
pip install pre-commit
```

#### Verify Installation

```bash
pre-commit --version
# Should output: pre-commit 2.x.x or higher
```

#### Install Git Hooks

```bash
cd patgen_stm32
pre-commit install
```

This installs hooks that run automatically on `git commit`.

#### Test Pre-commit

```bash
pre-commit run --all-files
```

This may take a few minutes on first run (downloads clang-format, etc.).

**See also**: [Pre-commit Setup Guide](pre-commit.md)

---

### 5. Install Ruby (For Unit Tests)

Ruby is required for Ceedling unit testing framework.

#### Windows

1. Download Ruby+Devkit from [https://rubyinstaller.org/](https://rubyinstaller.org/)
2. Download version 3.0 or newer (e.g., Ruby+Devkit 3.4.x)
3. Run installer
4. **Important**: Check "Add Ruby executables to your PATH"
5. When prompted, run `ridk install` and select option 3 (MSYS2 and MINGW development toolchain)

#### Linux (Debian/Ubuntu)

```bash
sudo apt-get install ruby-full build-essential
```

#### Verify Installation

```bash
ruby --version
# Should output: ruby 3.0.0 or higher

gem --version
# Should output: 3.x.x or higher
```

---

### 6. Install Ceedling

Ceedling is the unit testing framework.

```bash
gem install ceedling
```

This will also install dependencies: Unity, CMock, etc.

#### Verify Installation

```bash
ceedling version
# Should output: Ceedling:: 0.31.x or higher
```

#### Test Ceedling

```bash
cd patgen_stm32/Tests/test_unit
ceedling test:all
```

**See also**: [Ceedling Setup Guide](ceedling.md)

---

### 7. Install STM32CubeIDE

STM32CubeIDE is the primary development environment for firmware.

**See**: [STM32CubeIDE Setup Guide](stm32cubeide.md) for detailed instructions.

**Quick steps**:
1. Download from [ST website](https://www.st.com/en/development-tools/stm32cubeide.html)
2. Install (requires ST account - free)
3. Launch and create workspace
4. Import project: `File → Import → Existing Projects into Workspace`
5. Select `patgen_stm32/` directory

---

## Recommended Optional Tools

### Serial Terminal

For viewing STM32 UART output:

- **Windows**: [PuTTY](https://www.putty.org/), [Tera Term](https://ttssh2.osdn.jp/)
- **Linux**: `minicom`, `screen`, or `picocom`
  ```bash
  sudo apt-get install minicom
  minicom -D /dev/ttyACM0 -b 115200
  ```

### Text Editor / IDE

For editing documentation and scripts:

- [VS Code](https://code.visualstudio.com/) (recommended)
- [Sublime Text](https://www.sublimetext.com/)
- [Notepad++](https://notepad-plus-plus.org/) (Windows)

Recommended VS Code extensions:
- C/C++ (Microsoft)
- Markdown All in One
- GitLens
- YAML

### Git GUI Clients

- [Sourcetree](https://www.sourcetreeapp.com/)
---

## Platform-Specific Notes

### Windows Subsystem for Linux (WSL)

If using WSL for development:

1. Install WSL2: [Microsoft WSL Documentation](https://docs.microsoft.com/en-us/windows/wsl/install)
2. Install Ubuntu from Microsoft Store
3. Follow Linux instructions above within WSL
4. **Note**: STM32CubeIDE must run in Windows, not WSL
5. Access files from Windows: `/mnt/c/Users/YourName/...`

### Linux Permissions

USB device access requires adding user to dialout group:

```bash
sudo usermod -a -G dialout $USER
sudo usermod -a -G plugdev $USER
# Log out and back in for changes to take effect
```

---

## Verification

After completing setup, verify everything works:

### 1. Git
```bash
git --version
git config user.name
git config user.email
```

### 2. Python and Pre-commit
```bash
python3 --version
pip3 --version
pre-commit --version
```

### 3. Ruby and Ceedling
```bash
ruby --version
gem --version
ceedling version
```

### 4. Repository and Hooks
```bash
cd patgen_stm32
pre-commit run --all-files  # Should pass
```

### 5. Unit Tests
```bash
cd Tests/test_unit
ceedling test:all  # Should pass
```

### 6. STM32CubeIDE
- Launch STM32CubeIDE
- Import project
- Build (Ctrl+B)
- Should complete with 0 errors

---

## Troubleshooting

### Git: Permission Denied (publickey)

**Problem**: Cannot clone repository

**Solution**:
1. Generate SSH key: `ssh-keygen -t ed25519`
2. Add public key to GitLab: Settings > SSH Keys
3. Test: `ssh -T git@versioning.advans-group.com`

### Python: Command Not Found

**Problem**: `python3` or `pip3` not found

**Solution**:
- Verify Python is in PATH
- Windows: Reinstall Python, check "Add to PATH"
- Linux: Use full path `/usr/bin/python3`

### Pre-commit: Command Not Found

**Problem**: `pre-commit` not found after pip install

**Solution**:
- Add Python Scripts directory to PATH
- Windows: `C:\Users\YourName\AppData\Local\Programs\Python\Python3X\Scripts`
- Linux: `~/.local/bin`

### Ruby: Permission Denied

**Problem**: `gem install` fails with permission error

**Solution**:
- Don't use `sudo` with gem install
- Use user-local gem installation (default on modern Ruby)
- Or use Ruby version manager (rbenv, rvm)

### Ceedling: Tests Fail to Build

**Problem**: Compiler not found

**Solution**:
- Linux: Install build tools: `sudo apt-get install build-essential`
- Windows: Ensure MSYS2/MinGW installed (via Ruby installer)
---

## Next Steps

Once your environment is set up:

1. **Import project into STM32CubeIDE**: [STM32CubeIDE Guide](stm32cubeide.md)
2. **Build and flash firmware**: [Onboarding Guide - Step 2](../ONBOARDING.md#step-2-build-and-flash)
3. **Read architecture documentation**: [ARCHITECTURE.md](../ARCHITECTURE.md)
4. **Start contributing**: [Onboarding Guide](../ONBOARDING.md)

---

**Need Help?** Check the [Troubleshooting section](../ONBOARDING.md#troubleshooting) or ask your mentor.
