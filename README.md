# Orchestrator Plugin

A Claude Code plugin for multi-agent orchestration where specialized Claude agents work together on complex software development tasks through file-based communication.

## Overview

The Orchestrator plugin enables multiple specialized Claude agents (Planner, Developer, Reviewer) to collaborate on tasks by:

- **Agent Isolation**: Each agent runs as a separate Claude CLI invocation with no shared context
- **File-Based Communication**: Agents communicate through structured artifacts (JSON files)
- **Iterative Workflow**: Agents work in phases with review/feedback loops
- **Configurable Agents**: Customize agent behaviors, system prompts, and workflows

## Architecture

```
User Task
   ↓
┌──────────────────────────────────────────────────────────┐
│ ITERATION LOOP (configurable max)                        │
│                                                           │
│  1. PLANNER (first iteration only)                       │
│     Input: User task                                      │
│     Output: .claude/orchestrator/artifacts/plan.json     │
│     ↓                                                     │
│  2. DEVELOPER                                             │
│     Input: plan.json, review.json (if exists)            │
│     Output: .claude/orchestrator/artifacts/implementation/│
│     ↓                                                     │
│  3. REVIEWER                                              │
│     Input: plan.json, implementation/                     │
│     Output: .claude/orchestrator/artifacts/review.json   │
│     ↓                                                     │
│  ┌─────────────┐                                          │
│  │ Approved?   │──Yes──→ DONE ✓                          │
│  └─────────────┘                                          │
│        │                                                  │
│        No                                                 │
│        │                                                  │
│        └──→ Back to Step 2 (Dev fixes issues)            │
│                                                           │
└──────────────────────────────────────────────────────────┘
```

## Installation

```bash
# Clone the repository
git clone https://github.com/litterboks/claude_orchestrator.git ~/orchestrator
chmod +x ~/orchestrator/scripts/*.sh

# Start Claude with the plugin
claude --plugin-dir ~/orchestrator
```

See [INSTALL.md](INSTALL.md) for detailed installation instructions and troubleshooting.

## Quick Start

### 1. Start Claude with the Plugin

```bash
claude --plugin-dir ~/orchestrator
```

**Tip:** Create an alias to avoid typing this every time:
```bash
alias claude-orch='claude --plugin-dir ~/orchestrator'
```

### 2. Configure Agents (First Time)

```
/orchestrator:configure
```

This launches an interactive wizard to set up your agents. Default configurations are provided.

### 3. Start Orchestration

```
/orchestrator:orchestrate "Build a REST API for todos with CRUD operations, input validation, and tests"
```

### 4. Check Status

```
/orchestrator:status
```

## Commands

### `/orchestrator:orchestrate`

Start multi-agent orchestration with a task.

**Usage:**
```bash
/orchestrator:orchestrate "Your task description"
```

**Behavior:**
- Uses agent configuration from `.claude/orchestrator.local.md`
- Creates artifacts in `.claude/orchestrator/artifacts/`
- Displays verbose output with agent progress
- Allows user to respond to agent questions in real-time
- Shows summary when complete

### `/orchestrator:configure`

Interactive wizard to configure agents.

**Usage:**
```bash
/orchestrator:configure
```

**Features:**
- Guided setup with default answers
- Configures agent roles, system prompts, models
- Saves to `.claude/orchestrator.local.md`
- Can be manually edited after creation

### `/orchestrator:status`

Check current orchestration status.

**Usage:**
```bash
/orchestrator:status
```

**Shows:**
- Current iteration number
- Which agent is currently running
- Short summary of progress (from artifacts)
- Recent events

## Configuration

### Default Agent Configuration

The plugin ships with three pre-configured agents:

1. **Planner**: Creates detailed implementation plans (uses Opus by default)
2. **Developer**: Implements code according to plans (uses Sonnet by default)
3. **Reviewer**: Reviews implementations and provides feedback (uses Sonnet by default)

### Model Configuration

Each agent can use a different Claude model. The recommended configuration is:

- **Opus** (`claude-opus-4-5-20251101`) - For the **Planner** agent
  - Best for complex reasoning and architectural decisions
  - Superior at understanding requirements and creating detailed plans

- **Sonnet** (`claude-sonnet-4-5-20250929`) - For **Developer** and **Reviewer** agents
  - Balanced performance and cost
  - Excellent for implementation and code review tasks

- **Haiku** (`claude-haiku-4-0-20250107`) - For simple, fast tasks
  - Good for formatters, linters, or simple validation agents

**Example configuration:**

```yaml
agents:
  planner:
    role: "Planner"
    model: "claude-opus-4-5-20251101"    # Use Opus for planning
    # ... system prompt ...

  dev:
    role: "Developer"
    model: "claude-sonnet-4-5-20250929"  # Use Sonnet for dev work
    # ... system prompt ...

  reviewer:
    role: "Reviewer"
    model: "claude-sonnet-4-5-20250929"  # Use Sonnet for review
    # ... system prompt ...
```

This configuration optimizes for quality where it matters most (planning) while maintaining cost-effectiveness for execution tasks.

### Custom Agents

You can add custom agents by editing `.claude/orchestrator.local.md`:

```yaml
---
agents:
  tester:
    role: "Tester"
    systemPrompt: "You write and run comprehensive tests..."
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "TESTS_COMPLETE"

workflow:
  - planner
  - dev
  - tester
  - reviewer

maxIterations: 10
---
```

### Workflow Customization

Configure agent execution order in settings:

```yaml
workflow:
  - planner
  - designer    # Custom agent
  - dev
  - reviewer
```

### Parallel Execution

Run multiple agents in parallel (e.g., frontend and backend developers):

```yaml
workflow:
  - planner
  - parallel:
      - frontend-dev
      - backend-dev
  - reviewer
```

## Skills

The plugin includes two skills that Claude can use:

### orchestrator-usage

Provides guidance on:
- When to use orchestrator vs regular Claude
- Writing effective prompts for orchestration
- Troubleshooting common issues
- Examples for different project types

### multi-agent-patterns

Documents agent patterns:
- Standard planner/dev/reviewer workflow
- Additional agent roles (tester, designer, documenter)
- Custom workflow design
- System prompt best practices

## File Structure

```
orchestrator/
├── .claude-plugin/
│   └── plugin.json
├── commands/
│   ├── orchestrate.md
│   ├── configure.md
│   └── status.md
├── skills/
│   ├── orchestrator-usage/
│   │   └── SKILL.md
│   └── multi-agent-patterns/
│       └── SKILL.md
├── scripts/
│   ├── orchestrator.sh
│   ├── configure-agents.sh
│   └── run-agent.sh
└── README.md
```

## Artifacts

Orchestrator creates artifacts in `.claude/orchestrator/`:

```
.claude/orchestrator/
├── artifacts/
│   ├── plan.json              # From Planner
│   ├── review.json            # From Reviewer
│   ├── status.json            # Current status
│   └── implementation/        # From Developer
│       └── dev_output.txt
└── orchestrator.local.md      # Agent configuration
```

## Best Practices

### Task Prompts

Write clear, specific task descriptions:

```bash
# Good
/orchestrator:orchestrate "Build a todo REST API with:
- CRUD endpoints (GET, POST, PUT, DELETE)
- Input validation using Joi
- Unit tests with Jest (>80% coverage)
- Error handling middleware
- API documentation"

# Not as good
/orchestrator:orchestrate "Make a todo app"
```

### Agent Prompts

For custom agents, write focused system prompts:

```yaml
systemPrompt: |
  You are a Test Engineer. Your job is to:
  1. Read the implementation from artifacts/implementation/
  2. Write comprehensive unit and integration tests
  3. Run tests and report results
  4. Output test files to artifacts/tests/

  You do NOT implement features. You only test.

  Signal completion: <signal>TESTS_COMPLETE</signal>
```

### Iteration Limits

Set reasonable max iterations:

```yaml
maxIterations: 15  # Prevents infinite loops
```

## Troubleshooting

### Orchestration Not Starting

- Check that `.claude/orchestrator.local.md` exists and is valid
- Run `/orchestrator:configure` to regenerate configuration
- Verify Claude CLI is accessible from command line

### Agents Not Producing Expected Output

- Check agent system prompts in configuration
- Review artifacts in `.claude/orchestrator/artifacts/`
- Increase verbosity to see full agent output

### Review Never Approves

- Check reviewer system prompt and approval criteria
- Manually review `review.json` to see issues
- Adjust max iterations or reviewer prompt

## Examples

See the `orchestrator-usage` skill for detailed examples of:
- Web API development
- CLI tool creation
- Code refactoring projects

## License

MIT

## Contributing

Contributions welcome! Please submit issues and pull requests.
