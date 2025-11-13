# Scripts

This directory contains utility scripts for the PATGEN project.

## sync_docs_to_wiki.sh

Synchronizes documentation files from the `docs/` directory to the GitLab wiki.

### Prerequisites

You need a GitLab personal access token with the following permissions:
- `api` (full API access)
- `write_repository` (write access to repositories)

### Setup

#### 1. Create a Personal Access Token

1. Log in to your GitLab instance at `https://versioning.advans-group.com`
2. Navigate to **User Settings** → **Access Tokens**
3. Create a new token with:
   - **Name**: `GITLAB_TOKEN` (or any descriptive name)
   - **Scopes**: `api` and `write_repository`
   - **Expiration**: Set to 1 year
4. Click **Create personal access token**
5. **Copy the token immediately** (it won't be shown again)
   - The token will look like: `mJbaGxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx0r6u1e`

#### 2. Configure the Token

**Option A: Temporary (current session only)**

Run this command in your terminal, replacing with your actual token:

```bash
export GITLAB_TOKEN="mJbaGxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx0r6u1e"
```

This export only lasts for the current terminal session. You'll need to run it again if you close the terminal.

**Option B: Permanent (recommended)**

Add the token to your shell configuration file:

For **Bash** users (most common on Linux/WSL):
```bash
echo 'export GITLAB_TOKEN="mJbaGxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx0r6u1e"' >> ~/.bashrc
source ~/.bashrc
```

**Security Note**: Never commit your token to git or share it publicly.

### Usage

#### Run the Sync Script

From the `patgen_stm32/` directory:

```bash
./scripts/sync_docs_to_wiki.sh
```

Or from anywhere:

```bash
cd /path/to/patgen_stm32
./scripts/sync_docs_to_wiki.sh
```

#### What It Does

The script will:
1. Clone your GitLab wiki repository
2. Copy the following files to the wiki:
   - `docs/ONBOARDING.md` → `Onboarding.md`
   - `docs/HANDOVER_TEMPLATE.md` → `Handover-Template.md`
   - `docs/CONTRIBUTORS.md` → `Team-Roster.md`
3. Commit changes with a timestamp
4. Push to the wiki

**Documentation Strategy**: Technical documentation stays in MkDocs (`docs/` folder), while team/process docs are synced to the wiki for easy editing.

#### Expected Output

```
>>> Sync docs/ vers Wiki...
Cloning into '/tmp/...'...
[main xxxxxxx] Sync docs from repo 2025-10-31T16:11:44+01:00
 2 files changed, 43 insertions(+)
Enumerating objects: 5, done.
...
To https://versioning.advans-group.com/elsys-design/patgen_stm32/patgen_stm32.wiki.git
   xxxxxxx..yyyyyyy  main -> main
```

If there are no changes, you'll see:
```
Aucun changement à pousser
```

### Troubleshooting

**Error: "fatal: could not read Username"**
- Your `GITLAB_TOKEN` environment variable is not set
- Run `echo $GITLAB_TOKEN` to verify it's set
- Re-export the token or source your shell config file

**Error: "remote: HTTP Basic: Access denied"**
- Your token may have expired or lacks the required permissions
- Create a new token with `api` and `write_repository` scopes

**Error: "wiki.git not found"**
- Ensure your project's wiki is enabled in GitLab
- Go to your project settings and enable the wiki feature

---

## generate_weekly.sh

Automatically generates a weekly report of closed GitLab issues and commits it to the repository.

### Prerequisites

#### 1. Install jq (JSON processor)

**Manual Installation (recommended if you don't have package managers)**

1. Download the Windows executable:
   - Go to: https://github.com/jqlang/jq/releases/latest
   - Download `jq-win64.exe`

2. Rename and place in your PATH:
   ```bash
   # Create a bin directory in your home folder (if it doesn't exist)
   mkdir -p ~/bin

   # Move the downloaded file and rename it
   mv ~/Downloads/jq-windows-amd64.exe ~/bin/jq.exe

   # Add to PATH by adding this line to ~/.bashrc
   echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
   source ~/.bashrc
   ```

**For WSL/Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install jq
```

**Verify installation:**
```bash
jq --version
```

#### 2. GitLab Token

The script uses the same `GITLAB_TOKEN` environment variable as the wiki sync script. If you already set it up for `sync_docs_to_wiki.sh`, you're good to go.

If not, follow the token setup instructions in the [sync_docs_to_wiki.sh](#1-create-a-personal-access-token) section above.

### Usage

#### Run the Weekly Report Generator

From the `patgen_stm32/` directory:

```bash
./scripts/generate_weekly.sh
```

Or from anywhere:

```bash
cd /path/to/patgen_stm32
./scripts/generate_weekly.sh
```

#### What It Does

The script will:
1. Query the GitLab API for issues closed since last Monday
2. Generate a markdown report in `reports/weekly/YYYY-MM-DD-weekly.md`
3. Format each issue as a list item with title and URL
4. Commit the report to the repository
5. Push the commit (or skip if no changes)

#### Expected Output

```
# Weekly Report – 2025-10-31
## Closed issues since last week
- Fix SPI initialization bug (#42) (https://versioning.advans-group.com/...)
- Update command protocol documentation (#38) (https://versioning.advans-group.com/...)
```

The report file will be created at:
```
patgen_stm32/reports/weekly/2025-10-31-weekly.md
```

### Automation

This script is designed to be run automatically, for example via CI/CD or a cron job.

**Example: Weekly cron job (runs every Monday at 9 AM)**

Add to your crontab:
```bash
crontab -e
```

Add this line:
```
0 9 * * 1 cd /path/to/patgen_stm32 && ./scripts/generate_weekly.sh
```

### Troubleshooting

**Error: "jq: command not found"**
- Install `jq` using the instructions in the Prerequisites section above
- Verify with `which jq` or `jq --version`

**Error: "GITLAB_TOKEN not set"**
- Export the token: `export GITLAB_TOKEN="your-token-here"`
- Or ensure it's in your `~/.bashrc` file

**Error: "curl: command not found"**
- Install curl: `sudo apt install curl` (Ubuntu/Debian)

**No issues in the report**
- This is normal if no issues were closed in the last week
- The script will still create a report file with an empty issues section
