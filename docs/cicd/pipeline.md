# GitLab CI/CD Pipeline

Overview of the PATGEN CI/CD pipeline configuration.

## Pipeline Stages

The pipeline (`.gitlab-ci.yml`) consists of the following stages:

```
lint → docs → weekly → build → test
```

### Stage 1: lint

**Purpose**: Code quality checks

**Jobs**:
- `lint`: Runs pre-commit hooks on all files

**Runs on**: Every commit, every branch

**Configuration**:
```yaml
lint:
  stage: lint
  image: python:3.11
  before_script:
    - pip install pre-commit
  script:
    - pre-commit run --all-files
```

**What it checks**:
- clang-format (code formatting)
- Trailing whitespace
- End-of-file issues
- Line endings (LF)
- YAML syntax
- Large files (> 500KB)

### Stage 2: docs

**Purpose**: Documentation synchronization

**Jobs**:
- `sync_wiki`: Syncs documentation to GitLab Wiki

**Runs on**: `main` branch only

**Configuration**:
```yaml
sync_wiki:
  stage: docs
  image: alpine/git
  script:
    - chmod +x scripts/sync_docs_to_wiki.sh
    - ./scripts/sync_docs_to_wiki.sh
  only:
    - main
```

**Requirements**:
- `GITLAB_TOKEN` CI/CD variable (set in GitLab project settings)

### Stage 3: weekly

**Purpose**: Automated weekly reports

**Jobs**:
- `weekly_report`: Generates report of closed issues from past week

**Runs on**: Scheduled pipelines only

**Configuration**:
```yaml
weekly_report:
  stage: weekly
  image: curlimages/curl:latest
  script:
    - apk add jq git
    - bash scripts/generate_weekly.sh
  only:
    - schedules
```

**Artifacts**: `reports/weekly/YYYY-MM-DD-weekly.md`

### Stage 4: build

**Purpose**: Build firmware (future)

**Status**: Not yet implemented

**Planned**:
- Build STM32 firmware using Docker image with ARM GCC
- Generate `.elf` and `.bin` artifacts
- Upload binaries as artifacts

### Stage 5: test

**Purpose**: Run unit tests (future)

**Status**: Not yet implemented

**Planned**:
- Run Ceedling unit tests
- Generate coverage report
- Publish test results

## CI/CD Variables

Set in **Settings → CI/CD → Variables**:

| Variable | Purpose | Scope |
|----------|---------|-------|
| `GITLAB_TOKEN` | Access token for wiki sync | Protected |
| `GIT_DEPTH` | Shallow clone depth (set to `0` for full history) | All |

## Pipeline Workflow

### On Every Commit

```mermaid
flowchart TD
    COMMIT["Commit pushed"]
    LINT["lint job runs"]
    PASS["Pass: Pipeline continues"]
    FAIL["Fail: Pipeline stops"]
    FUTURE["(build, test jobs - future)"]

    COMMIT --> LINT
    LINT -->|Pass| PASS
    LINT -->|Fail| FAIL
    COMMIT --> FUTURE
```

### On Main Branch

```mermaid
flowchart TD
    MERGE["Commit merged to main"]
    LINT["lint job runs"]
    WIKI["sync_wiki job runs"]
    CLONE["Clones wiki repo"]
    COPY["Copies ONBOARDING.md,<br/>HANDOVER_TEMPLATE.md"]
    COMMIT["Commits and pushes to wiki"]
    RESULT["Success/Fail"]
    FUTURE["(build, test jobs - future)"]

    MERGE --> LINT
    MERGE --> WIKI
    MERGE --> FUTURE
    WIKI --> CLONE
    CLONE --> COPY
    COPY --> COMMIT
    COMMIT --> RESULT
```

### On Schedule (Weekly)

```mermaid
flowchart TD
    SCHEDULE["Scheduled pipeline triggered"]
    WEEKLY["weekly_report job runs"]
    FETCH["Fetches closed issues<br/>from past week"]
    GENERATE["Generates markdown report"]
    COMMIT["Commits report to repo"]
    RESULT["Success/Fail"]

    SCHEDULE --> WEEKLY
    WEEKLY --> FETCH
    FETCH --> GENERATE
    GENERATE --> COMMIT
    COMMIT --> RESULT
```

## Viewing Pipeline Results

### In GitLab UI

1. Navigate to **CI/CD → Pipelines**
2. Click on pipeline to view jobs
3. Click on job to view logs
4. Download artifacts (if any)

### Pipeline Status Badge

Add to README.md:
```markdown
![Pipeline Status](https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/badges/main/pipeline.svg)
```

## Troubleshooting Pipelines

### lint Job Fails

**Problem**: Pre-commit checks fail

**Solution**:
1. Run locally: `pre-commit run --all-files`
2. Fix issues
3. Commit and push

### sync_wiki Job Fails

**Problem**: `GITLAB_TOKEN` not set or invalid

**Solution**:
1. Generate personal access token in GitLab
2. Add to CI/CD variables: **Settings → CI/CD → Variables**
3. Ensure scope includes `api` and `write_repository`

**Problem**: Wiki repository not accessible

**Solution**:
- Ensure wiki is enabled: **Settings → General → Visibility → Wiki**
- Initialize wiki (create at least one page manually)

### weekly_report Job Fails

**Problem**: `GITLAB_TOKEN` not set

**Solution**: Same as `sync_wiki` above

**Problem**: `jq` command not found

**Solution**: Already handled in script (installs via `apk add jq`)

## Extending the Pipeline

### Add Firmware Build Job

Edit `.gitlab-ci.yml`:

```yaml
build_firmware:
  stage: build
  image: gcc-arm-none-eabi:latest  # Use appropriate Docker image
  script:
    - cd patgen_stm32
    - make clean
    - make all
  artifacts:
    paths:
      - patgen_stm32/build/*.elf
      - patgen_stm32/build/*.bin
    expire_in: 1 week
```

### Add Unit Test Job

Edit `.gitlab-ci.yml`:

```yaml
unit_tests:
  stage: test
  image: ruby:3.2
  before_script:
    - gem install ceedling
  script:
    - cd Tests/test_unit
    - ceedling test:all
  artifacts:
    reports:
      junit: Tests/test_unit/build/artifacts/test/*.xml
```

### Add MkDocs Build Job

Edit `.gitlab-ci.yml`:

```yaml
build_docs:
  stage: docs
  image: python:3.11
  before_script:
    - pip install mkdocs mkdocs-material pymdown-extensions
  script:
    - cd docs
    - mkdocs build --clean -d public
  artifacts:
    paths:
      - docs/public
  only:
    - main
```

## Best Practices

1. **Test locally before pushing**: Run `pre-commit run --all-files`
2. **Check pipeline status**: Before merging MR
3. **Fix pipeline failures promptly**: Don't merge with failing pipeline
4. **Keep jobs fast**: Use caching, minimal images
5. **Use artifacts**: For build outputs, test reports

## Scheduled Pipelines

### Configure Weekly Report Schedule

1. Navigate to **CI/CD → Schedules**
2. Click **New schedule**
3. Set:
   - **Description**: Weekly Report
   - **Interval pattern**: `0 8 * * 1` (Every Monday at 8 AM)
   - **Target branch**: `main`
4. Save

## References

- [GitLab CI/CD Documentation](https://docs.gitlab.com/ee/ci/)
- [CI Jobs Guide](jobs.md)

---

For questions on CI/CD, consult this documentation or ask your mentor.
