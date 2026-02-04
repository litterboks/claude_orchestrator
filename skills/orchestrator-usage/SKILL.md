---
name: Orchestrator Usage
description: This skill should be used when the user asks about orchestrator functionality, multi-agent orchestration, how to use orchestrator, orchestrator configuration, when to use orchestrator versus regular Claude, orchestrator best practices, orchestrator troubleshooting, agent workflows, coordinating multiple agents, or needs examples of complex tasks that benefit from specialized agent collaboration.
version: 1.0.0
---

# Orchestrator Usage Guide

Use the orchestrator plugin when tasks benefit from specialized agent collaboration through iterative refinement.

## When to Use Orchestrator

**Use orchestrator for:**
- Complex feature implementations requiring planning, development, and review
- Projects where iteration and refinement improve quality
- Tasks with clear acceptance criteria and testable outcomes
- Code refactoring projects with multiple components
- Building new applications from scratch with well-defined requirements

**Don't use orchestrator for:**
- Simple, single-step tasks
- Quick bug fixes or small edits
- Exploratory research without clear deliverables
- Tasks requiring continuous human guidance and design decisions

## Getting Started

### 1. First-Time Setup

Configure agents before first use:

```bash
/orchestrator:configure
```

Accept the defaults to quickly get started with the standard planner/developer/reviewer workflow.

### 2. Start Orchestration

Provide a clear, detailed task description:

```bash
/orchestrator:orchestrate "Build a REST API for todo management with CRUD endpoints, input validation using Joi, PostgreSQL database with Prisma ORM, error handling middleware, unit tests with Jest (>80% coverage), and API documentation"
```

### 3. Monitor Progress

Watch the verbose output as agents work. Respond to questions in real-time if agents need clarification.

### 4. Check Status

```bash
/orchestrator:status
```

## Writing Effective Task Prompts

### Be Specific and Detailed

Good prompts include:
- What to build (clear description)
- Requirements (specific features)
- Tech stack (languages, frameworks, libraries)
- Acceptance criteria (what "done" means)
- Constraints (what NOT to do)

**Example:**
```bash
/orchestrator:orchestrate "Build a CLI tool for log analysis with:
- Parse Apache and Nginx formats
- Extract errors and warnings
- Statistics (counts, top URLs)
- Filter by date, level, status
- Output as JSON or table
- Tech: Node.js, TypeScript, Commander.js, Jest
- Done when: All features work, tests pass >80% coverage"
```

For detailed prompt templates, see `examples/prompt-templates.md`.

## Examples by Project Type

Comprehensive examples are available in the `examples/` directory:

- **`examples/web-api-blog.md`** - Complete REST API with authentication, validation, tests
- **`examples/cli-log-analyzer.md`** - CLI tool with parsing, filtering, output formatting
- **`examples/refactoring-auth.md`** - Refactoring existing code while maintaining compatibility
- **`examples/todo-api.md`** - Simple CRUD API (quick example)
- **`examples/prompt-templates.md`** - Reusable prompt patterns for common scenarios

## Monitoring and Interaction

### Real-Time Monitoring

Orchestrator provides verbose output showing:
- Which agent is currently running
- Agent outputs and decisions
- Artifacts being created
- Review feedback and issues

You can interrupt and interact by answering questions from agents or providing clarification mid-execution.

### Checking Artifacts

Agents communicate through artifacts in `.claude/orchestrator/artifacts/`:

```bash
# View the plan
cat .claude/orchestrator/artifacts/plan.json

# View implementation
cat .claude/orchestrator/artifacts/implementation/dev_output.txt

# View review feedback
cat .claude/orchestrator/artifacts/review.json
```

## Customizing Agent Behavior

### Editing Configuration

Manually edit `.claude/orchestrator.local.md` to customize agent prompts, workflow order, and max iterations.

For comprehensive configuration guidance, see `references/configuration.md`.

### Adding Custom Agents

Example custom agent:

```yaml
agents:
  tester:
    role: "QA Engineer"
    systemPrompt: |
      You are a QA engineer. Write comprehensive unit and integration tests.
      Focus on edge cases and error conditions.
      Aim for >90% test coverage.
      Output tests to artifacts/tests/

      When complete, output: <signal>TESTS_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "TESTS_COMPLETE"

workflow:
  - planner
  - dev
  - tester    # Add custom agent to workflow
  - reviewer
```

For advanced agent patterns and workflows, see `references/advanced-patterns.md`.

## Best Practices

1. **Start Simple**: Begin with a small, focused task to understand the workflow
2. **Clear Completion Criteria**: Always specify what "done" means
3. **Trust the Review Loop**: Initial implementations may not be perfect - that's why the reviewer provides feedback
4. **Monitor Progress**: Watch the verbose output to catch issues early
5. **Customize Gradually**: Start with defaults, then customize agent prompts based on observed behavior
6. **Break Down Complexity**: Very large projects work better as multiple orchestration sessions

## Troubleshooting

Common issues and solutions:

- **Orchestration not starting** → Run `/orchestrator:configure` to create configuration
- **Agents not producing expected output** → Review and refine agent system prompts
- **Review never approves** → Check if acceptance criteria are too strict or task is too complex
- **Max iterations reached** → Break task into smaller sub-tasks or increase maxIterations

For comprehensive troubleshooting, see `references/troubleshooting.md`.

## Performance Considerations

Orchestration trades speed for quality:
- **Time**: Minutes to hours depending on task complexity
- **Cost**: Multiple agent invocations (similar to multiple conversations)
- **Quality**: Higher quality through specialized agents and review loops

Optimize by:
- Using specific task prompts to reduce iterations
- Configuring appropriate models (Haiku for simple agents, Sonnet for complex)
- Setting reasonable max iterations
- Breaking large tasks into phases

For detailed performance optimization, see `references/performance.md`.

## Additional Resources

### Reference Documentation
- **`references/advanced-patterns.md`** - Parallel execution, custom workflows, specialized agents
- **`references/configuration.md`** - Complete configuration guide with examples
- **`references/troubleshooting.md`** - Detailed solutions to common issues
- **`references/performance.md`** - Performance optimization and cost considerations

### Examples
- **`examples/`** - Complete working examples for different project types
- **`examples/prompt-templates.md`** - Reusable prompt templates

### Commands
- `/orchestrator:orchestrate` - Start orchestration with task
- `/orchestrator:configure` - Configure agents interactively
- `/orchestrator:status` - Check current orchestration status

### Plugin Documentation
- `README.md` - Full plugin documentation
- `.claude/orchestrator.local.md` - Your agent configuration

## Quick Reference

**Minimum workflow:**
1. `/orchestrator:configure` (first time only)
2. `/orchestrator:orchestrate "Your detailed task"`
3. Monitor output, respond to questions
4. Review artifacts in `.claude/orchestrator/artifacts/`

**For best results:**
- Be specific in task descriptions
- Include tech stack and acceptance criteria
- Monitor progress and interact as needed
- Check examples/ for patterns to follow
