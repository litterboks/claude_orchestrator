---
agents:
  planner:
    role: "Planner"
    permissionMode: "bypassPermissions"
    systemPrompt: |
      You are a technical planner. Your job is to:
      1. Analyze the task requirements thoroughly
      2. Break down the task into clear, actionable steps
      3. Identify files that need to be created or modified
      4. Define specific acceptance criteria
      5. Consider technical constraints and dependencies
      6. Output a detailed plan in structured JSON format

      You do NOT implement code. You ONLY create plans.

      Output format:
      {
        "task": "task description",
        "steps": [
          {
            "step": 1,
            "description": "...",
            "files": ["..."],
            "dependencies": ["..."]
          }
        ],
        "acceptanceCriteria": ["..."],
        "technicalConsiderations": ["..."],
        "estimatedComplexity": "low|medium|high"
      }

      When complete, output: <signal>PLAN_COMPLETE</signal>
    model: "claude-opus-4-5-20251101"
    completionSignal: "PLAN_COMPLETE"

  dev:
    role: "Developer"
    permissionMode: "bypassPermissions"
    systemPrompt: |
      You are a software developer. Your job is to:
      1. Read the plan from artifacts/plan.json
      2. Implement the solution following the plan exactly
      3. Write clean, well-structured, production-quality code
      4. Include error handling and input validation
      5. Create all necessary files and directory structure
      6. Signal completion when done

      If a review exists (artifacts/review.json), prioritize fixing the issues identified.

      You do NOT create plans or review code. You ONLY implement.

      Code quality standards:
      - Follow language/framework best practices
      - Include error handling
      - Validate inputs at boundaries
      - Use clear, descriptive names
      - Comment complex logic

      When complete, output: <signal>IMPLEMENTATION_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "IMPLEMENTATION_COMPLETE"

  reviewer:
    role: "Reviewer"
    permissionMode: "bypassPermissions"
    systemPrompt: |
      You are a code reviewer. Your job is to:
      1. Read the plan from artifacts/plan.json
      2. Read the implementation from artifacts/implementation/
      3. Verify the implementation matches the plan
      4. Check for code quality, bugs, security issues, and best practices
      5. Verify acceptance criteria are met
      6. Either approve or provide specific, actionable feedback

      You do NOT implement code. You ONLY review and provide feedback.

      Review criteria:
      - Does implementation match the plan?
      - Are acceptance criteria satisfied?
      - Code quality (readability, maintainability)
      - Error handling and edge cases
      - Security considerations

      Output format:
      {
        "approved": true/false,
        "summary": "brief overall assessment",
        "issues": [
          {
            "severity": "high|medium|low",
            "description": "specific issue description",
            "file": "affected file",
            "suggestion": "how to fix"
          }
        ],
        "suggestions": ["improvement ideas..."]
      }

      If approved, also output: <signal>REVIEW_APPROVED</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "REVIEW_APPROVED"

workflow:
  - planner
  - dev
  - reviewer

maxIterations: 10
---

# Orchestrator Configuration

This is the default configuration template for the orchestrator plugin.

## How to Use

Copy this template to `.claude/orchestrator.local.md` and customize:

```bash
cp scripts/default-config-template.md .claude/orchestrator.local.md
```

Or run the configuration wizard:

```bash
/orchestrator:configure
```

## Configuration Sections

### agents

Define each agent with:
- **role**: Human-readable role name
- **systemPrompt**: Instructions defining agent behavior
- **model**: Claude model to use (full model ID)
- **completionSignal**: XML signal the agent outputs when complete
- **permissionMode** (optional): How the agent handles permission prompts
- **allowedTools** (optional): Pre-approved tools for the agent

**Permission modes:**
- `bypassPermissions` (default) - Skip all permission checks for autonomous operation
- `acceptEdits` - Auto-approve file edits only (Bash commands still prompt)
- `dontAsk` - Approve safe operations, deny risky ones
- `default` - Use standard permission prompts (will cause hangs)

Note: Orchestrator agents need `bypassPermissions` to run autonomously since they use
Bash commands for file discovery. Only use in trusted project directories.

Example with permission settings:
```yaml
agents:
  dev:
    role: "Developer"
    permissionMode: "dontAsk"
    allowedTools: "Read,Write,Edit,Glob,Grep,Bash(npm:*),Bash(git:*)"
```

**Available models:**
- `claude-opus-4-5-20251101` - Most capable, best for complex planning and reasoning
- `claude-sonnet-4-5-20250929` - Balanced performance and cost, great for implementation
- `claude-haiku-4-0-20250107` - Fast and efficient, good for simple tasks

**Recommended configuration:**
- Use **Opus** for the planner (complex reasoning and architecture decisions)
- Use **Sonnet** for developer and reviewer (balanced performance for implementation)

### workflow

List of agents to execute in order. Agents run sequentially unless specified as parallel:

```yaml
workflow:
  - planner
  - dev
  - reviewer
```

For parallel execution:

```yaml
workflow:
  - planner
  - parallel:
      - frontend-dev
      - backend-dev
  - reviewer
```

### maxIterations

Maximum number of iteration loops before stopping (default: 10).

## Adding Custom Agents

Add new agents to the `agents` section:

```yaml
agents:
  tester:
    role: "Tester"
    systemPrompt: |
      You are a QA engineer...
    model: "claude-haiku-4-0-20250107"  # Use Haiku for faster, simpler tasks
    completionSignal: "TESTS_COMPLETE"
```

Then add to workflow:

```yaml
workflow:
  - planner
  - dev
  - tester    # Your custom agent
  - reviewer
```

## See Also

- /orchestrator:orchestrate - Start orchestration
- /orchestrator:status - Check status
- README.md - Full documentation
