# CI Jobs Guide

Guide for adding and modifying GitLab CI jobs.

## Job Structure

Basic job template:

```yaml
job_name:
  stage: stage_name
  image: docker_image:tag
  before_script:
    - # Setup commands
  script:
    - # Main commands
  after_script:
    - # Cleanup commands (optional)
  artifacts:
    paths:
      - # Files to keep
    expire_in: 1 week
  only:
    - # Branches/conditions
  except:
    - # Exclusions
  when: on_success  # or: on_failure, always, manual
  allow_failure: false
```

## Adding a Build Job

Example: Build STM32 firmware

```yaml
build_firmware:
  stage: build
  image: registry.gitlab.com/elsys-design/docker-images/arm-gcc:latest
  script:
    - cd patgen_stm32
    - arm-none-eabi-gcc --version
    - make clean all
  artifacts:
    paths:
      - patgen_stm32/build/*.elf
      - patgen_stm32/build/*.bin
    expire_in: 2 weeks
  only:
    - branches
```

## Adding a Test Job

Example: Run Ceedling tests

```yaml
unit_tests:
  stage: test
  image: ruby:3.2
  before_script:
    - apt-get update && apt-get install -y build-essential
    - gem install ceedling
  script:
    - cd Tests/test_unit
    - ceedling test:all
  artifacts:
    when: always
    reports:
      junit: Tests/test_unit/build/artifacts/test/*.xml
    paths:
      - Tests/test_unit/build/artifacts/gcov/
```

## Common Job Patterns

### Conditional Execution

**Run only on main**:
```yaml
only:
  - main
```

**Run on all branches except main**:
```yaml
except:
  - main
```

**Run on merge requests**:
```yaml
only:
  - merge_requests
```

**Run on tags**:
```yaml
only:
  - tags
```

**Run on schedule**:
```yaml
only:
  - schedules
```

### Caching

Speed up jobs with caching:

```yaml
cache:
  key: ${CI_COMMIT_REF_SLUG}
  paths:
    - .cache/pip
    - ~/.gem
```

### Dependencies

Run jobs in sequence:

```yaml
test:
  stage: test
  dependencies:
    - build_firmware
  script:
    - ./run_tests.sh build/*.elf
```

### Matrix Jobs

Run job with multiple configurations:

```yaml
test:
  parallel:
    matrix:
      - COMPILER: [gcc-10, gcc-11, gcc-12]
  script:
    - CC=${COMPILER} make test
```

## Docker Images

Recommended images:

| Purpose | Image |
|---------|-------|
| Python | `python:3.11` |
| Ruby | `ruby:3.2` |
| ARM GCC | Custom (create Dockerfile) |
| Git operations | `alpine/git` |
| Docs | `python:3.11` (with mkdocs) |

### Custom Docker Image

Create `Dockerfile`:

```dockerfile
FROM ubuntu:22.04

# Install ARM GCC
RUN apt-get update && apt-get install -y \
    gcc-arm-none-eabi \
    make \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
```

Build and push:
```bash
docker build -t registry.gitlab.com/your-group/patgen_stm32/arm-gcc:latest .
docker push registry.gitlab.com/your-group/patgen_stm32/arm-gcc:latest
```

## Artifacts

### Collecting Build Outputs

```yaml
artifacts:
  paths:
    - build/*.elf
    - build/*.bin
  expire_in: 2 weeks
```

### Test Reports

```yaml
artifacts:
  reports:
    junit: test-results.xml
    coverage_report:
      coverage_format: cobertura
      path: coverage.xml
```

### Always Collect (Even on Failure)

```yaml
artifacts:
  when: always
  paths:
    - logs/
```

## Environment Variables

### Predefined Variables

GitLab provides many variables:

| Variable | Description |
|----------|-------------|
| `CI_COMMIT_SHA` | Commit hash |
| `CI_COMMIT_REF_NAME` | Branch/tag name |
| `CI_PROJECT_DIR` | Project directory |
| `CI_MERGE_REQUEST_IID` | MR number |

### Custom Variables

Set in **Settings → CI/CD → Variables** or in job:

```yaml
variables:
  BUILD_TYPE: "Release"
  VERBOSE: "1"
```

## Debugging Jobs

### Enable Debug Logging

Set variable `CI_DEBUG_TRACE: "true"` (only for debugging, then remove)

### Run Job Locally

Use GitLab Runner:

```bash
gitlab-runner exec docker job_name
```

### Interactive Debug

Add to job:

```yaml
script:
  - sleep 3600  # Pause for 1 hour
  - # Your commands
```

Then SSH into runner (if accessible).

## Best Practices

1. **Keep jobs fast**: < 10 minutes ideal
2. **Use caching**: Speed up repeated builds
3. **Fail fast**: Put quick checks first (lint before build)
4. **Artifacts**: Only keep necessary files
5. **Docker images**: Use specific tags, not `latest`
6. **Secrets**: Never print sensitive variables
7. **Retry**: Use `retry: 2` for flaky jobs

## Example: Complete Build + Test Pipeline

```yaml
stages:
  - lint
  - build
  - test
  - deploy

lint:
  stage: lint
  image: python:3.11
  script:
    - pip install pre-commit
    - pre-commit run --all-files

build_firmware:
  stage: build
  image: arm-gcc:latest
  script:
    - make clean all
  artifacts:
    paths:
      - build/*.elf

unit_tests:
  stage: test
  image: ruby:3.2
  before_script:
    - gem install ceedling
  script:
    - cd Tests/test_unit
    - ceedling test:all

deploy_docs:
  stage: deploy
  image: python:3.11
  script:
    - pip install mkdocs mkdocs-material
    - cd docs
    - mkdocs build -d public
  artifacts:
    paths:
      - docs/public
  only:
    - main
```

## References

- [GitLab CI/CD YAML Reference](https://docs.gitlab.com/ee/ci/yaml/)
- [Pipeline Overview](pipeline.md)
- [Docker Hub](https://hub.docker.com/)

---

For CI/CD assistance, consult this guide or ask your mentor.
