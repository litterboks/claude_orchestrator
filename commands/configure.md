---
description: "Configure orchestrator agents"
argument-hint: ""
allowed-tools: ["Bash", "Read", "Write"]
---

# Configure Command

Set up the orchestrator agent configuration by creating a default configuration file.

## Setup Process

Follow these steps:

1. **Check if configuration already exists:**

```!
test -f .claude/orchestrator.local.md && echo "Configuration already exists" || echo "Creating new configuration..."
```

2. **If configuration doesn't exist, create it:**

Read the default template using Read tool:
- File: `${CLAUDE_PLUGIN_ROOT}/scripts/default-config-template.md`

Then write it to the configuration location using Write tool:
- File: `.claude/orchestrator.local.md`
- Content: The template you just read

3. **Confirm the configuration was created:**

```!
if [ -f .claude/orchestrator.local.md ]; then
  echo "✓ Configuration created successfully at .claude/orchestrator.local.md"
  echo ""
  echo "Default configuration includes:"
  echo "  - Agents: planner, dev, reviewer"
  echo "  - Workflow: planner → dev → reviewer"
  echo "  - Max iterations: 10"
  echo ""
  echo "You can now use: /orchestrator:orchestrate \"Your task\""
  echo "To customize: edit .claude/orchestrator.local.md"
else
  echo "✗ Failed to create configuration"
fi
```

## What Gets Configured

The default configuration includes:
- **planner** - Creates implementation plans
- **dev** - Implements code according to plans
- **reviewer** - Reviews implementations and provides feedback
- **workflow** - Sequential: planner → dev → reviewer
- **maxIterations** - 10 (max review/fix cycles)

## Customization

After creation, users can edit `.claude/orchestrator.local.md` to:
- Modify agent system prompts
- Add custom agents (tester, designer, etc.)
- Change workflow order
- Adjust max iterations
- Configure parallel execution

## Next Steps

Once configured, users can:
- Start orchestration: `/orchestrator:orchestrate "Your task description"`
- Check status: `/orchestrator:status`
- View configuration: Read `.claude/orchestrator.local.md`
