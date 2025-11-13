## 🎓 New Developer Onboarding

Welcome to the PATGEN project! This issue will track your onboarding progress.

**Full Onboarding Guide**: [docs/ONBOARDING.md](https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/ONBOARDING)

---

### Step 1 — Environment Setup
- [ ] Git installed and configured
- [ ] Repository cloned
- [ ] STM32CubeIDE installed (version 1.15.0+)
- [ ] Python and pre-commit installed
- [ ] Ruby and Ceedling installed
- [ ] Pre-commit hooks installed (`pre-commit install`)

**Guide**: [Environment Setup](https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/ONBOARDING/#step-1-environment-setup)

---

### Step 2 — Build and Flash
- [ ] Project imported into STM32CubeIDE
- [ ] Firmware builds successfully (`Ctrl+B`)
- [ ] STM32 Nucleo-H753ZI board connected
- [ ] Firmware flashed successfully (`Run > Debug As > STM32 MCU Application`)
- [ ] Verified firmware operation (LED/UART logs)

**Guide**: [Build and Flash](https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/ONBOARDING/#step-2-build-and-flash)

---

### Step 3 — Documentation
- [ ] Read [ARCHITECTURE.md](https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/ARCHITECTURE)
- [ ] Read [README.md](https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/blob/main/README.md)
- [ ] Read [Tests/test_unit/README.md](https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/blob/main/Tests/README.md)
- [ ] Explored code structure (`Core/`, `Modules/`, `Tests/`)
- [ ] Ran unit tests successfully (`cd Tests/test_unit && ceedling test:all`)

**Guide**: [Documentation](https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/ONBOARDING/#step-3-documentation)

---

### Step 4 — Git Workflow
- [ ] Created personal feature branch: `feature/<your-name>/onboarding-practice`
- [ ] Made test commit (e.g., added self to CONTRIBUTORS.md)
- [ ] Pushed branch to GitLab
- [ ] Created merge request
- [ ] Understand MR review process

**Guide**: [Git Workflow](https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/ONBOARDING/#step-4-git-workflow)

---

### Step 5 — Communication
- [ ] Added to [CONTRIBUTORS.md](https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/blob/main/docs/CONTRIBUTORS.md)
- [ ] Joined internal chat channel
- [ ] GitLab notifications enabled
- [ ] Met with mentor/team lead
- [ ] Access verified (repo, CI/CD, wiki)

**Guide**: [Communication](https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/ONBOARDING/#step-5-communication-and-collaboration)

---

### Next Steps
- [ ] Assigned first task (issue #XXX)
- [ ] Ready to contribute!

**Troubleshooting**: See [ONBOARDING.md - Troubleshooting](https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/ONBOARDING/#troubleshooting)

---

**Mentor**: @[mentor-username]
**Start Date**: [YYYY-MM-DD]
**Expected Completion**: [YYYY-MM-DD] (typically 2-4 hours)

/label ~"onboarding" ~"documentation"
