# Installation Guide

This guide shows how to install the Orchestrator plugin for Claude Code.

## Prerequisites

- [Claude Code CLI](https://claude.com/claude-code) installed and configured
- Git (for cloning from repository)
- Bash shell (comes with Git Bash on Windows, native on macOS/Linux)

## Installation

### Step 1: Clone the repository

Choose a location for the plugin (your home directory is recommended):

```bash
cd ~
git clone https://github.com/litterboks/claude_orchestrator.git orchestrator
```

### Step 2: Make scripts executable

```bash
chmod +x ~/orchestrator/scripts/*.sh
```

### Step 3: Use with Claude Code

Start Claude with the plugin directory flag:

```bash
claude --plugin-dir ~/orchestrator
```

The `/orchestrator:` commands will now be available in your Claude session.

---

## Usage

Once Claude starts with the plugin loaded:

### First Time Setup

Configure the agents:
```
/orchestrator:configure
```

Follow the wizard and accept defaults for quick setup.

### Run an Orchestration

```
/orchestrator:orchestrate "Build a REST API for todos with CRUD operations"
```

### Check Status

```
/orchestrator:status
```

---

## Create an Alias (Optional but Recommended)

To avoid typing `--plugin-dir` every time, create an alias:

**On macOS/Linux (add to ~/.bashrc or ~/.zshrc):**
```bash
alias claude-orch='claude --plugin-dir ~/orchestrator'
```

**On Windows (PowerShell profile):**
```powershell
function claude-orch { claude --plugin-dir "$HOME\orchestrator" $args }
```

Then reload your shell and use:
```bash
claude-orch
```

---

## Updating

To update to the latest version:

```bash
cd ~/orchestrator
git pull origin main
```

---

## Verification

After starting Claude with `--plugin-dir`, verify the plugin loaded:

1. Type `/orchestrator:` and press Tab - you should see command completions
2. Or run `/help` to see all available commands

---

## Troubleshooting

### Commands not showing up

**Problem:** `/orchestrator:` commands don't appear

**Solutions:**
1. Verify you started Claude with `--plugin-dir ~/orchestrator`
2. Check the path is correct: `ls ~/orchestrator/.claude-plugin/plugin.json`
3. Ensure scripts are executable: `ls -la ~/orchestrator/scripts/*.sh`

### Configuration file not found

**Problem:** "Error: Configuration file not found"

**Solution:**
```
/orchestrator:configure
```
Accept defaults to create the config file.

### Permission denied

**Problem:** Permission denied when running scripts (macOS/Linux)

**Solution:**
```bash
chmod +x ~/orchestrator/scripts/*.sh
```

### Windows: Bash not found

**Problem:** "bash is either misspelled or could not be found"

**Solutions:**
1. Install [Git for Windows](https://git-scm.com/download/win) (includes Git Bash)
2. Or use [WSL (Windows Subsystem for Linux)](https://learn.microsoft.com/en-us/windows/wsl/install)

---

## Uninstallation

To remove the plugin:

```bash
rm -rf ~/orchestrator
```

Your project-specific configs (`.claude/orchestrator.local.md` in working directories) will remain untouched.

---

## Alternative: Project-Specific Installation

If you want the plugin available in specific projects only:

```bash
# In your project directory
git clone https://github.com/litterboks/claude_orchestrator.git .orchestrator
chmod +x .orchestrator/scripts/*.sh

# Start Claude with the plugin
claude --plugin-dir .orchestrator
```

---

## Next Steps

1. Read the [README.md](README.md) for detailed documentation
2. Check out [example prompts](skills/orchestrator-usage/examples/)
3. Review the [CHANGELOG.md](CHANGELOG.md) for recent updates
4. Customize your agents in `.claude/orchestrator.local.md`

---

## Support

- **Documentation**: See [README.md](README.md)
- **Issues**: Report bugs on [GitHub Issues](https://github.com/litterboks/claude_orchestrator/issues)
- **Examples**: Check [skills/orchestrator-usage/examples/](skills/orchestrator-usage/examples/)
