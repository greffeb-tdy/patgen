# Deployment Guide

This guide explains how to update the GitLab Wiki and deploy MkDocs documentation to GitLab Pages.

---

## 1. Updating the GitLab Wiki

The wiki is automatically synced from selected documentation files in the main repository.

### First-Time Setup

**Step 1: Create GitLab Personal Access Token**

1. Go to: `https://versioning.advans-group.com/-/user_settings/personal_access_tokens`
2. Click **Add new token**
3. Configure:
   - **Token name**: `GITLAB_TOKEN`
   - **Expiration date**: 1 year from now
   - **Scopes**: ✅ `api` and ✅ `write_repository`
4. Click **Create personal access token**
5. **COPY THE TOKEN** (looks like: `glpat-xxxxxxxxxxxxxxxxxxxxx`)

**Step 2: Add Token to Environment**

```bash
# Add to .bashrc for persistence
echo 'export GITLAB_TOKEN="glpat-your-actual-token-here"' >> ~/.bashrc
source ~/.bashrc

# Verify it's set
echo $GITLAB_TOKEN
```

### Manual Wiki Sync

Run the sync script from the project root:

```bash
cd /mnt/c/Users/UF556BGR/0-Workspace/PATGEN/patgen_stm32
./scripts/sync_docs_to_wiki.sh
```

**What gets synced:**
- `docs/ONBOARDING.md` → Wiki: `Onboarding.md`
- `docs/HANDOVER_TEMPLATE.md` → Wiki: `Handover-Template.md`
- `docs/CONTRIBUTORS.md` → Wiki: `Team-Roster.md`

**View wiki at**: `https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/wikis/home`

### Automatic Wiki Sync (CI/CD)

The wiki syncs automatically on every push to the `main` branch.

**Setup CI/CD Token** (one-time):

1. Go to: `https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/settings/ci_cd`
2. Expand **Variables**
3. Click **Add variable**
4. Configure:
   - **Key**: `GITLAB_TOKEN`
   - **Value**: Your personal access token (from Step 1)
   - **Type**: Variable
   - **Flags**: ✅ Mask variable (hide in logs)
   - **Protected**: ✅ Yes (only runs on protected branches)
5. Click **Add variable**

Now the wiki will auto-sync on every push to `main`!

---

## 2. Deploying MkDocs to GitLab Pages

GitLab Pages hosts your MkDocs documentation as a static website.

### Setup (One-Time)

**Step 1: Enable GitLab Pages**

GitLab Pages should be enabled by default, but verify:

1. Go to: `https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/settings/pages`
2. Ensure Pages is enabled
3. Your Pages URL: `https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/`

**Step 2: Add GITLAB_TOKEN for CI/CD**

If you already added it for wiki sync, you're done! Otherwise, follow the instructions in **Automatic Wiki Sync** above.

**Step 3: Push to Main Branch**

The GitLab Pages deployment happens automatically when you push to `main`:

```bash
git add .
git commit -m "docs: Add GitLab Pages deployment"
git push origin main
```

### View Deployment Status

1. Go to: `https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/pipelines`
2. Click on the latest pipeline
3. You should see two jobs in the **docs** stage:
   - ✅ `sync_wiki` - Syncs to GitLab Wiki
   - ✅ `pages` - Builds and deploys MkDocs

### Access Your Documentation

After the `pages` job succeeds (usually 2-3 minutes):

**MkDocs Site**: `https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/`

### Troubleshooting

**Problem**: "pages" job fails with "Config file not found"
- **Solution**: Ensure `mkdocs.yml` is in the project root (not in `docs/`)

**Problem**: Documentation shows broken links
- **Solution**: Run `mkdocs serve` locally to test before pushing

**Problem**: Pages URL shows 404
- **Solution**:
  - Check that the `pages` job completed successfully
  - Wait 5-10 minutes for DNS propagation
  - Verify Pages is enabled in `Settings > Pages`

**Problem**: GITLAB_TOKEN not found
- **Solution**: Add the token as a CI/CD variable (see "Automatic Wiki Sync" above)

---

## 3. Local Testing

Before pushing changes, always test locally:

### Test MkDocs Locally

```bash
cd /mnt/c/Users/UF556BGR/0-Workspace/PATGEN/patgen_stm32

# Install dependencies (first time only)
pip install mkdocs mkdocs-material mkdocs-git-revision-date-localized-plugin

# Serve locally
mkdocs serve
```

Open `http://127.0.0.1:8000` in your browser.

**Check for:**
- ✅ No broken links
- ✅ All pages load correctly
- ✅ Navigation works
- ✅ Search functionality works

### Test Wiki Sync Locally

```bash
# Ensure GITLAB_TOKEN is set
echo $GITLAB_TOKEN

# Run sync
./scripts/sync_docs_to_wiki.sh
```

Check the wiki at: `https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/wikis/home`

---

## 4. Workflow Summary

### For Documentation Updates

1. **Edit** documentation files in `docs/`
2. **Test locally**: `mkdocs serve`
3. **Commit**: `git commit -m "docs: update architecture guide"`
4. **Push**: `git push origin main`
5. **Verify**:
   - Wiki auto-updates (for synced files)
   - GitLab Pages auto-deploys (all docs)

### For Wiki-Only Updates

If you only want to update the wiki without changing technical docs:

1. **Edit** one of the synced files (`docs/ONBOARDING.md`, `docs/CONTRIBUTORS.md`, `docs/HANDOVER_TEMPLATE.md`)
2. **Run**: `./scripts/sync_docs_to_wiki.sh`
3. **Verify**: Check the wiki

---

## 5. CI/CD Pipeline Overview

```mermaid
flowchart TD
    PUSH["PUSH<br/>to main branch"]
    LINT["STAGE 1<br/>lint<br/>(Pre-commit hooks:<br/>format, YAML validation)"]
    DOCS["STAGE 2<br/>docs"]
    WIKI["sync_wiki<br/>(to Wiki)"]
    PAGES["pages<br/>(GitLab)"]
    OUTPUT["OUTPUT<br/>✅ Wiki<br/>✅ Pages"]

    PUSH --> LINT
    LINT --> DOCS
    DOCS --> WIKI
    DOCS --> PAGES
    WIKI --> OUTPUT
    PAGES --> OUTPUT
```

**Stages:**
1. **lint**: Ensures code quality
2. **docs**: Deploys documentation (wiki + pages)
3. **weekly**: Generates reports (scheduled only)
4. **build/test**: Future firmware build and unit tests

---

## 6. Quick Reference

### Commands

```bash
# Update wiki manually
./scripts/sync_docs_to_wiki.sh

# Preview docs locally
mkdocs serve

# Build docs locally
mkdocs build

# Check GitLab token
echo $GITLAB_TOKEN
```

### URLs

| Resource | URL |
|----------|-----|
| **GitLab Wiki** | https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/wikis/home |
| **GitLab Pages** | https://gitlab-pages.advans-group.com/patgen-stm32-4302c6/ |
| **Pipelines** | https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/pipelines |
| **CI/CD Settings** | https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/settings/ci_cd |
| **Pages Settings** | https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32/-/settings/pages |

### Files

| File | Purpose |
|------|---------|
| `mkdocs.yml` | MkDocs configuration (must be in root) |
| `.gitlab-ci.yml` | CI/CD pipeline configuration |
| `scripts/sync_docs_to_wiki.sh` | Wiki sync script |
| `docs/` | All documentation source files |

---

## 7. Next Steps

1. ✅ Test locally: `mkdocs serve`
2. ✅ Add GITLAB_TOKEN to CI/CD variables
3. ✅ Push to main: `git push origin main`
4. ✅ Check pipeline status
5. ✅ Access your deployed documentation!

**Need Help?** See `docs/cicd/pipeline.md` or ask your team lead.
