# Installation Guide

This guide shows how to install the Orchestrator plugin for Claude Code.

## Prerequisites

- [Claude Code CLI](https://claude.com/claude-code) installed and configured
- Git (for cloning from repository)
- Bash shell (comes with Git Bash on Windows, native on macOS/Linux)

## Method 1: Install from GitHub (Recommended)

### Step 1: Clone the repository

```bash
# Clone to a temporary location
git clone https://github.com/YOUR-USERNAME/claude-orchestrator.git /tmp/orchestrator

# Or if using SSH
git clone git@github.com:YOUR-USERNAME/claude-orchestrator.git /tmp/orchestrator
```

### Step 2: Copy to Claude plugins directory

**On macOS/Linux:**
```bash
mkdir -p ~/.claude/plugins
cp -r /tmp/orchestrator ~/.claude/plugins/
```

**On Windows (Git Bash or WSL):**
```bash
mkdir -p ~/.claude/plugins
cp -r /tmp/orchestrator ~/.claude/plugins/
```

**On Windows (PowerShell):**
```powershell
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.claude\plugins"
Copy-Item -Recurse "C:\tmp\orchestrator" "$env:USERPROFILE\.claude\plugins\"
```

### Step 3: Verify installation

```bash
claude /help
# You should see orchestrator commands listed
```

### Step 4: Configure agents

```bash
claude /orchestrator:configure
```

Follow the interactive wizard. Accept defaults for quick setup.

## Method 2: Direct Download (No Git Required)

### Step 1: Download the plugin

1. Go to the [releases page](https://github.com/YOUR-USERNAME/claude-orchestrator/releases)
2. Download the latest `orchestrator-vX.X.X.zip`
3. Extract the ZIP file

### Step 2: Copy to Claude plugins directory

Follow the same directory copy steps as Method 1, Step 2.

## Method 3: Manual Installation from Zip

If you received the plugin as a zip file:

1. **Extract** the `orchestrator.zip` file
2. **Copy** the extracted `orchestrator/` folder to:
   - **macOS/Linux**: `~/.claude/plugins/orchestrator/`
   - **Windows**: `%USERPROFILE%\.claude\plugins\orchestrator\`
3. **Configure** by running: `claude /orchestrator:configure`

## Verification

Check that the plugin is installed:

```bash
# List available plugins
ls ~/.claude/plugins/

# You should see "orchestrator" directory
```

Try the status command:

```bash
claude /orchestrator:status
# Should show "No orchestration running" (this is correct)
```

## Quick Start

Once installed, try your first orchestration:

```bash
claude /orchestrator:orchestrate "Create a simple JavaScript function that greets a user by name"
```

Watch as the Planner, Developer, and Reviewer agents collaborate!

## Configuration

The plugin stores configuration in `.claude/orchestrator.local.md` in your working directory.

**Default models:**
- Planner: Claude Opus 4.5 (best for planning)
- Developer: Claude Sonnet 4.5 (best for implementation)
- Reviewer: Claude Sonnet 4.5 (best for review)

To customize agents:

```bash
claude /orchestrator:configure
```

Or manually edit `.claude/orchestrator.local.md`.

## Troubleshooting

### Plugin not found

**Problem:** `/orchestrator:orchestrate` command not recognized

**Solutions:**
1. Verify plugin is in correct directory: `ls ~/.claude/plugins/orchestrator/`
2. Check `.claude-plugin/plugin.json` exists
3. Restart Claude Code
4. Check Claude Code version (requires v2.0+)

### Configuration file not found

**Problem:** "Error: Configuration file not found"

**Solution:**
```bash
claude /orchestrator:configure
# Accept defaults to create config
```

### Scripts not executable (macOS/Linux)

**Problem:** Permission denied when running scripts

**Solution:**
```bash
chmod +x ~/.claude/plugins/orchestrator/scripts/*.sh
```

### Windows: Bash not found

**Problem:** "bash is either misspelled or could not be found"

**Solutions:**
1. Install [Git for Windows](https://git-scm.com/download/win) (includes Git Bash)
2. Or use [WSL (Windows Subsystem for Linux)](https://learn.microsoft.com/en-us/windows/wsl/install)

## Updates

To update the plugin:

**From Git:**
```bash
cd ~/.claude/plugins/orchestrator
git pull origin main
```

**Manual:**
1. Download latest release
2. Backup your `.claude/orchestrator.local.md` config
3. Replace plugin directory
4. Restore your config file

## Uninstallation

To remove the plugin:

```bash
rm -rf ~/.claude/plugins/orchestrator
```

Your project-specific configs (`.claude/orchestrator.local.md` in working directories) will remain untouched.

## Support

- **Documentation**: See [README.md](README.md)
- **Issues**: Report bugs on [GitHub Issues](https://github.com/YOUR-USERNAME/claude-orchestrator/issues)
- **Examples**: Check [skills/orchestrator-usage/examples/](skills/orchestrator-usage/examples/)

## Next Steps

1. Read the [README.md](README.md) for detailed documentation
2. Check out [example prompts](skills/orchestrator-usage/examples/)
3. Review the [CHANGELOG.md](CHANGELOG.md) for recent updates
4. Customize your agents in `.claude/orchestrator.local.md`
