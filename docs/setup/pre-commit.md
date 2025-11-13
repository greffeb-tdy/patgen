# Pre-commit Hooks Setup and Troubleshooting

This guide covers setting up and troubleshooting pre-commit hooks in PATGEN.

## What are Pre-commit Hooks?

Pre-commit hooks are scripts that run automatically before each `git commit` to:
- Format code with clang-format
- Remove trailing whitespace
- Fix end-of-file issues
- Normalize line endings
- Validate YAML syntax
- Block large files

This ensures consistent code quality across the team.

## Installation

### Prerequisites

- Python 3.8+ and pip
- Git

### Install Pre-commit

```bash
# Linux
pip3 install pre-commit

# Windows
pip install pre-commit
```

Verify:
```bash
pre-commit --version
# Should output: pre-commit 2.x.x or newer
```

### Install Git Hooks

Navigate to repository and install hooks:

```bash
cd patgen_stm32
pre-commit install
```

Output:
```
pre-commit installed at .git/hooks/pre-commit
```

This creates `.git/hooks/pre-commit` script that runs automatically on commit.

## What Hooks Do

The project uses these hooks (configured in `.pre-commit-config.yaml`):

### 1. clang-format

**Purpose**: Format C/C++ code with consistent style

**Config**:
- Version: 16.0.0
- Style: Based on `.clang-format` file
- **Excluded**: `Core/`, `Drivers/`, `.ioc`, `.ld`, HAL files

**What it fixes**:
- Indentation (tabs → 4 spaces)
- Brace placement
- Spacing around operators
- Line wrapping

### 2. trailing-whitespace

**Purpose**: Remove trailing spaces at end of lines

### 3. end-of-file-fixer

**Purpose**: Ensure files end with single newline

### 4. mixed-line-ending

**Purpose**: Normalize line endings to LF (Unix-style)

**Important**: STM32 generated files may have CRLF; these are excluded.

### 5. check-yaml

**Purpose**: Validate YAML syntax

**Applies to**: `.gitlab-ci.yml`, `project.yml`, `mkdocs.yml`

### 6. check-added-large-files

**Purpose**: Prevent committing files > 500KB

**Reason**: Binaries should not be in Git (use Git LFS if needed)

## Usage

### Automatic (On Commit)

Hooks run automatically on `git commit`:

```bash
git add file.c
git commit -m "feat: Add new feature"
```

If hooks modify files:
```
Trim Trailing Whitespace...................................Passed
Fix End of Files...........................................Failed
- hook id: end-of-file-fixer
- exit code: 1
- files were modified by this hook

Fixing file.c
```

**Action required**: Re-add and commit:
```bash
git add file.c
git commit -m "feat: Add new feature"
```

### Manual Run

Run on all files:
```bash
pre-commit run --all-files
```

Run on staged files only:
```bash
pre-commit run
```

Run specific hook:
```bash
pre-commit run clang-format --all-files
```

### Skip Hooks (Emergency Only)

To skip hooks on commit (not recommended):
```bash
git commit --no-verify -m "fix: Emergency hotfix"
```

**Warning**: Only use in emergencies (e.g., critical production bug). CI pipeline will still check.

## Configuration

### .pre-commit-config.yaml

Located at repository root. Key sections:

```yaml
repos:
  - repo: https://github.com/pre-commit/mirrors-clang-format
    rev: v16.0.0
    hooks:
      - id: clang-format
        exclude: ^(Core/|Drivers/BSP/|Drivers/CMSIS/|Drivers/STM32H7xx_HAL_Driver/|.*\.ioc$|.*\.ld$)
        args: ['-i']

  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.4.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: mixed-line-ending
        args: ['--fix=lf']
      - id: check-yaml
      - id: check-added-large-files
        args: ['--maxkb=500']
```

### .clang-format

Defines code style. Key settings:

```yaml
BasedOnStyle: LLVM
IndentWidth: 4
UseTab: Never
ColumnLimit: 100
AllowShortFunctionsOnASingleLine: Empty
BreakBeforeBraces: Linux
```

## Exclusions

Hooks **do not run** on:
- `Core/` — STM32CubeMX generated
- `Drivers/STM32H7xx_HAL_Driver/` — ST HAL library
- `Drivers/CMSIS/` — ARM CMSIS
- `Drivers/BSP/` — Board Support Package
- `*.ioc` — STM32CubeMX project files
- `*.ld` — Linker scripts

**Reason**: These files are auto-generated and should not be manually formatted.

## Troubleshooting

### "pre-commit: command not found"

**Problem**: Pre-commit not in PATH after installation

**Solution**:

- **Windows**: Add Python Scripts to PATH
  - Path: `C:\Users\YourName\AppData\Local\Programs\Python\Python3X\Scripts`
  - Or reinstall Python, check "Add to PATH"

- **Linux**: Add to PATH
  ```bash
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
  source ~/.bashrc
  ```

- Verify: `which pre-commit`

### Hooks Don't Run on Commit

**Problem**: `git commit` doesn't trigger hooks

**Solution**:

1. Check hooks installed:
   ```bash
   ls -la .git/hooks/pre-commit
   ```
   Should exist and be executable.

2. Reinstall hooks:
   ```bash
   pre-commit uninstall
   pre-commit install
   ```

3. Verify config:
   ```bash
   pre-commit run --all-files
   ```

### clang-format Takes Forever to Download

**Problem**: First run downloads clang-format (large file, 40+ MB)

**Solution**:
- Be patient, only happens once
- Downloads to `~/.cache/pre-commit/`
- Use wired connection if possible

### clang-format Fails with Binary Error

**Problem**: "clang-format failed to start"

**Solution**:
- Clear cache:
  ```bash
  pre-commit clean
  pre-commit install-hooks
  ```
- Re-run:
  ```bash
  pre-commit run --all-files
  ```

### Hooks Modify STM32 Generated Files

**Problem**: clang-format changes `Core/Src/main.c`

**Solution**:
- Check `.pre-commit-config.yaml` excludes `Core/`
- Update config if needed
- Regenerate file from STM32CubeMX

### "File contains merge conflict markers"

**Problem**: Attempted to commit file with `<<<<<<< HEAD`

**Solution**:
- Resolve merge conflicts
- Remove conflict markers
- Re-add and commit

### Commit Fails: "Too Large File"

**Problem**: File exceeds 500KB limit

**Solution**:
- Remove binary from staging: `git reset HEAD largefile.bin`
- Use Git LFS for large files
- Or adjust limit in `.pre-commit-config.yaml` (not recommended)

### YAML Check Fails

**Problem**: "check-yaml failed"

**Solution**:
- Fix YAML syntax errors
- Common issues:
  - Inconsistent indentation
  - Missing quotes around special chars
  - Invalid boolean values
- Use YAML validator: [yamllint.com](https://yamllint.com)

### Line Ending Issues (Windows)

**Problem**: Hooks keep modifying line endings

**Solution**:
- Ensure Git is configured for LF:
  ```bash
  git config core.autocrlf input
  ```
- Refresh files:
  ```bash
  git rm --cached -r .
  git reset --hard
  ```

### Hooks Run on Excluded Files

**Problem**: clang-format modifies HAL driver files

**Solution**:
- Verify exclusion pattern in `.pre-commit-config.yaml`
- Pattern should be: `^(Core/|Drivers/|...)`
- Update and re-run:
  ```bash
  pre-commit run --all-files
  ```

## Advanced Usage

### Update Hook Versions

Update to latest hook versions:

```bash
pre-commit autoupdate
```

This updates `.pre-commit-config.yaml` with latest versions.

### Add Custom Hook

Edit `.pre-commit-config.yaml`:

```yaml
- repo: local
  hooks:
    - id: check-copyright
      name: Check Copyright Header
      entry: scripts/check_copyright.sh
      language: script
      files: \.(c|h)$
```

### Bypass Specific Hook

To skip only one hook:

```bash
SKIP=clang-format git commit -m "fix: Quick fix"
```

### Run Hooks in CI

Hooks run automatically in GitLab CI (see `.gitlab-ci.yml`):

```yaml
lint:
  stage: lint
  script:
    - pre-commit run --all-files
```

## Best Practices

### Commit Frequently

Format issues are easier to fix in small commits.

### Run Before Push

Before pushing:
```bash
pre-commit run --all-files
```

Ensures CI won't fail on formatting.

### Don't Skip Hooks

Skipping hooks leads to:
- CI pipeline failures
- Merge conflicts
- Inconsistent code style

### Update Regularly

Update hooks quarterly:
```bash
pre-commit autoupdate
git add .pre-commit-config.yaml
git commit -m "chore: Update pre-commit hooks"
```

## Integration with STM32CubeMX

### Workflow

1. Modify `.ioc` file in STM32CubeMX
2. Generate code
3. STM32CubeMX updates `Core/` files
4. **Don't commit `Core/` files** (excluded from formatting)
5. Commit changes to `Modules/` (your code in USER sections)

### Preserving User Code

Always use USER CODE sections:

```c
/* USER CODE BEGIN Includes */
#include "my_module.h"  // This is preserved
/* USER CODE END Includes */
```

Pre-commit hooks won't touch code in USER sections if `Core/` is excluded.

## Troubleshooting Workflow

1. **Check installation**:
   ```bash
   pre-commit --version
   pre-commit run --all-files
   ```

2. **Reinstall hooks**:
   ```bash
   pre-commit clean
   pre-commit install
   ```

3. **Clear cache**:
   ```bash
   rm -rf ~/.cache/pre-commit
   pre-commit install-hooks
   ```

4. **Test manually**:
   ```bash
   pre-commit run clang-format --all-files
   ```

5. **Check Git config**:
   ```bash
   git config core.autocrlf  # Should be: input or false
   git config core.eol       # Should be: lf
   ```

## Next Steps

- **Commit code**: Hooks run automatically
- **Check CI**: See [CI/CD Pipeline](../cicd/pipeline.md)
- **Code review**: Ensure consistent formatting

---

**Need Help?** Check [Environment Setup](environment.md) or ask your mentor.
