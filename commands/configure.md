---
description: "Configure orchestrator agents interactively"
argument-hint: "[--upgrade|--check]"
allowed-tools: ["Bash", "Read", "Write", "AskUserQuestion"]
---

# Configure Command

Interactive wizard to configure or upgrade orchestrator agents.

## Step 1: Check Current State

First, check if configuration exists:

```!
test -f .claude/orchestrator.local.md && echo "CONFIG_EXISTS=true" || echo "CONFIG_EXISTS=false"
```

Then check if it has permissionMode:

```!
grep -q "permissionMode:" .claude/orchestrator.local.md 2>/dev/null && echo "HAS_PERMISSION_MODE=true" || echo "HAS_PERMISSION_MODE=false"
```

## Step 2: Based on Current State

### If `--check` argument provided:

Read `.claude/orchestrator.local.md` and display a summary showing:
- Which agents are configured (their role, model, permissionMode)
- The workflow order
- Max iterations setting

Then stop - no changes needed.

### If `--upgrade` argument provided:

Skip to the "Upgrade Existing Configuration" section below.

### If config exists (CONFIG_EXISTS=true):

Use **AskUserQuestion** to ask what the user wants to do:

**Question**: "Configuration already exists. What would you like to do?"
**Options**:
1. "Upgrade existing config" - Add missing features like permissionMode while keeping customizations
2. "Replace with fresh config" - Backup existing and create new default config
3. "Just show current config" - Display current settings without changes

Based on their answer, proceed to the appropriate section below.

### If config doesn't exist (CONFIG_EXISTS=false):

Proceed directly to "Create New Configuration" below.

---

## Upgrade Existing Configuration

Read the current config file to identify which agents exist and which are missing `permissionMode`.

For each agent that doesn't have `permissionMode`, use **AskUserQuestion**:

**Question**: "Agent '[agent-name]' is missing permissionMode. What mode should it use?"
**Options**:
1. "acceptEdits (recommended)" - Auto-approve file edits without prompts
2. "dontAsk" - Approve safe operations, deny risky ones
3. "Skip" - Don't add permissionMode to this agent

For each agent where user selected a permission mode (not Skip), use the **Edit** tool to add `permissionMode: "[chosen-mode]"` after the agent's `role:` line.

After processing all agents, copy any missing agent template files by reading from the plugin's agents directory and writing to `.claude/orchestrator/agents/`.

Display summary of changes made.

---

## Replace with Fresh Configuration

First backup the existing config:

```!
cp .claude/orchestrator.local.md ".claude/orchestrator.local.md.backup.$(date +%Y%m%d_%H%M%S)"
echo "Backup created"
```

Then proceed to "Create New Configuration".

---

## Create New Configuration

### Ask Configuration Questions

Use **AskUserQuestion** for each setting:

**Question 1**: "Which permission mode should agents use by default?"
- Options:
  1. "acceptEdits (recommended)" - Auto-approve file edits
  2. "dontAsk" - Approve safe, deny risky
  3. "bypassPermissions" - Skip all checks (sandboxed only)

**Question 2**: "Which model should the Planner use?"
- Options:
  1. "opus (recommended)" - Most capable, best for planning
  2. "sonnet" - Balanced performance
  3. "haiku" - Fast, for simple tasks

**Question 3**: "Which model should Developer and Reviewer use?"
- Options:
  1. "sonnet (recommended)" - Balanced for implementation
  2. "opus" - Most capable
  3. "haiku" - Fast, cheaper

**Question 4**: "Maximum iterations before stopping?"
- Options:
  1. "10 (default)" - Good balance
  2. "5" - Faster, less refinement
  3. "20" - More iterations for complex tasks

### Generate Configuration

Create the directories:

```!
mkdir -p .claude/orchestrator/agents
```

Read the default template from the plugin directory (use Read tool on the file path that the plugin provides, typically found via CLAUDE_PLUGIN_ROOT environment variable or the plugin's scripts/default-config-template.md).

Modify the template content:
- Replace model values based on user's choices:
  - opus → claude-opus-4-5-20251101
  - sonnet → claude-sonnet-4-5-20250929
  - haiku → claude-haiku-4-0-20250107
- Set permissionMode values to user's choice
- Set maxIterations to user's choice

Write the customized config to `.claude/orchestrator.local.md`.

Copy agent template files (planner.md, dev.md, reviewer.md) from the plugin's agents directory to `.claude/orchestrator/agents/` if they don't already exist.

---

## Final Summary

Display what was configured:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✓ Configuration Complete
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Configuration: .claude/orchestrator.local.md
Agent templates: .claude/orchestrator/agents/

Agents configured:
- planner (model: [model], permissionMode: [mode])
- dev (model: [model], permissionMode: [mode])
- reviewer (model: [model], permissionMode: [mode])

Workflow: planner → dev → reviewer
Max iterations: [N]

Next steps:
- Start orchestration: /orchestrator:orchestrate "Your task"
- Check status: /orchestrator:status
- Customize agents: Edit .claude/orchestrator/agents/*.md
```

---

## Tips

- **acceptEdits** permission mode prevents agents from hanging on file permission prompts
- Opus is best for planning complex architectures
- Sonnet is cost-effective for implementation and review
- Agent templates in `.claude/orchestrator/agents/` override inline prompts in the config
