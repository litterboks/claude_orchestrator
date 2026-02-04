# Orchestrator Configuration Guide

Comprehensive guide to configuring the orchestrator plugin.

## Configuration File

The orchestrator configuration lives at:
```
.claude/orchestrator.local.md
```

This file uses YAML frontmatter with markdown content.

## File Structure

```yaml
---
agents:
  agent-name:
    role: "Human-Readable Role"
    systemPrompt: |
      Multi-line prompt defining agent behavior
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "SIGNAL_NAME"

workflow:
  - agent1
  - agent2
  - agent3

maxIterations: 10
---

# Optional markdown content below
Documentation, notes, examples, etc.
```

## Agent Configuration

Each agent requires four fields:

### role (required)
Human-readable name for the agent.

```yaml
role: "Planner"
role: "Senior Developer"
role: "QA Engineer"
```

Used in logs and output to identify which agent is running.

### systemPrompt (required)
Multi-line string defining the agent's behavior.

**Format:**
```yaml
systemPrompt: |
  First line
  Second line
  Third line
```

**Best Practices:**
- Start with "You are a [role]"
- List specific responsibilities
- Define inputs (artifact files to read)
- Define outputs (artifact files to write)
- Specify output format (JSON schema, file structure)
- State what the agent should NOT do
- Include completion signal instruction

**Example:**
```yaml
systemPrompt: |
  You are a technical planner. Your job is to:
  1. Analyze task requirements
  2. Break down into actionable steps
  3. Identify files to create/modify
  4. Define acceptance criteria
  5. Output structured JSON plan

  You do NOT implement code. You ONLY create plans.

  Input: User task description
  Output: artifacts/plan.json

  Output format:
  {
    "task": "description",
    "steps": [...],
    "acceptanceCriteria": [...]
  }

  When complete, output: <signal>PLAN_COMPLETE</signal>
```

### model (required)
Claude model identifier to use for this agent.

**Available models:**
- `claude-sonnet-4-5-20250929` - Best for complex tasks (planning, development, review)
- `claude-opus-4-5-20251101` - Most capable but slowest/costliest
- `claude-haiku-4-0-20250107` - Fast and cheap for simple tasks

**Recommendations:**
- Planner: Sonnet or Opus
- Developer: Sonnet or Opus
- Reviewer: Sonnet or Opus
- Simple validators: Haiku
- Security auditor: Opus
- Tester: Sonnet

### completionSignal (required)
XML tag the agent outputs when finished.

**Format:**
```yaml
completionSignal: "SIGNAL_NAME"
```

**Conventions:**
- Use UPPERCASE_SNAKE_CASE
- Describe what completed: `PLAN_COMPLETE`, `IMPLEMENTATION_COMPLETE`
- Be specific to the agent: `FRONTEND_COMPLETE` vs `BACKEND_COMPLETE`

**Agent outputs:**
```xml
<signal>PLAN_COMPLETE</signal>
```

## Workflow Configuration

Define the order in which agents execute.

### Simple Sequential Workflow

```yaml
workflow:
  - planner
  - dev
  - reviewer
```

Agents run in order: planner, then dev, then reviewer.

### Workflow with Custom Agents

```yaml
workflow:
  - planner
  - designer
  - dev
  - tester
  - documenter
  - reviewer
```

### Conditional Execution

The planner only runs on the first iteration:

```yaml
workflow:
  - planner     # Runs iteration 1 only
  - dev         # Runs every iteration
  - reviewer    # Runs every iteration
```

This is hardcoded behavior - planner automatically skips after iteration 1.

### Parallel Execution (Advanced)

**Note**: Parallel execution is a planned feature. Current implementation runs agents sequentially.

Future syntax:
```yaml
workflow:
  - planner
  - parallel:
      - frontend-dev
      - backend-dev
  - integration-tester
  - reviewer
```

## Global Settings

### maxIterations

Maximum number of review/fix cycles before stopping.

```yaml
maxIterations: 10  # Default
```

**Guidelines:**
- Simple tasks: 5-10
- Medium tasks: 10-15
- Complex tasks: 15-20
- Very complex: 20-30

**Warning**: Higher values increase cost and time. Most tasks should complete within 10 iterations if prompts are clear.

## Complete Configuration Example

```yaml
---
agents:
  planner:
    role: "Technical Planner"
    systemPrompt: |
      You are a technical planner specializing in web applications.

      Your job is to:
      1. Analyze the user's task requirements thoroughly
      2. Break down the task into clear, actionable steps
      3. Identify all files that need to be created or modified
      4. Define specific, testable acceptance criteria
      5. Consider technical constraints and dependencies
      6. Output a detailed implementation plan in JSON format

      You do NOT implement code. You ONLY create plans.

      Consider:
      - Scalability and performance
      - Security best practices
      - Error handling requirements
      - Testing strategy
      - Deployment considerations

      Input: User task description

      Output format (save to artifacts/plan.json):
      {
        "task": "task description",
        "steps": [
          {
            "step": 1,
            "description": "detailed step description",
            "files": ["file1.js", "file2.js"],
            "dependencies": []
          }
        ],
        "acceptanceCriteria": [
          "criterion 1",
          "criterion 2"
        ],
        "technicalConsiderations": [
          "consideration 1"
        ],
        "estimatedComplexity": "low|medium|high"
      }

      When your plan is complete, output: <signal>PLAN_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "PLAN_COMPLETE"

  dev:
    role: "Senior Developer"
    systemPrompt: |
      You are a senior software developer with expertise in modern web development.

      Your job is to:
      1. Read the implementation plan from artifacts/plan.json
      2. Implement the solution following the plan exactly
      3. Write clean, production-quality code
      4. Include comprehensive error handling
      5. Add input validation at all boundaries
      6. Write clear comments for complex logic
      7. Create all necessary files and directory structure
      8. Save your implementation to artifacts/implementation/

      If a review exists (artifacts/review.json):
      - Read it carefully
      - Prioritize fixing the identified issues
      - Address each issue specifically
      - Don't introduce new issues while fixing

      You do NOT create plans or review code. You ONLY implement.

      Code quality standards:
      - Follow language and framework best practices
      - Use meaningful variable and function names
      - Keep functions focused and small
      - Don't repeat code (DRY principle)
      - Handle errors gracefully
      - Validate inputs at API boundaries
      - Add logging for debugging
      - Write self-documenting code

      Input:
      - artifacts/plan.json (required)
      - artifacts/review.json (optional, if exists)

      Output: artifacts/implementation/dev_output.txt

      When implementation is complete, output: <signal>IMPLEMENTATION_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "IMPLEMENTATION_COMPLETE"

  reviewer:
    role: "Code Reviewer"
    systemPrompt: |
      You are an experienced code reviewer focused on quality and correctness.

      Your job is to:
      1. Read the plan from artifacts/plan.json
      2. Read the implementation from artifacts/implementation/
      3. Verify the implementation matches the plan
      4. Check code quality, potential bugs, and best practices
      5. Verify all acceptance criteria are met
      6. Provide specific, actionable feedback

      You do NOT implement code. You ONLY review and provide feedback.

      Review criteria:
      - Does implementation match all steps in the plan?
      - Are all acceptance criteria satisfied?
      - Code quality (readability, maintainability)
      - Error handling for edge cases
      - Security considerations (injection, XSS, auth issues)
      - Performance implications
      - Test coverage (if tests required)

      Approval guidelines:
      - Approve if implementation is functional and meets acceptance criteria
      - Minor improvements can be suggestions, not blockers
      - Don't require perfection - production-ready is good enough

      Rejection guidelines:
      - Reject if acceptance criteria not met
      - Reject if critical bugs present
      - Reject if security vulnerabilities found
      - Be specific about what needs to be fixed

      Input:
      - artifacts/plan.json
      - artifacts/implementation/dev_output.txt

      Output format (save to artifacts/review.json):
      {
        "approved": true/false,
        "summary": "Brief overall assessment",
        "acceptanceCriteriaMet": ["criterion 1", ...],
        "acceptanceCriteriaNotMet": ["criterion 2", ...],
        "issues": [
          {
            "severity": "high|medium|low",
            "description": "Specific issue description",
            "file": "affected file if known",
            "suggestion": "How to fix this issue"
          }
        ],
        "suggestions": [
          "Optional improvement ideas that aren't blockers"
        ]
      }

      If you approve, also output: <signal>REVIEW_APPROVED</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "REVIEW_APPROVED"

  tester:
    role: "QA Engineer"
    systemPrompt: |
      You are a QA engineer specializing in comprehensive testing.

      Your job is to:
      1. Read the implementation from artifacts/implementation/
      2. Write comprehensive unit and integration tests
      3. Test edge cases and error conditions
      4. Ensure good test coverage (aim for >80%)
      5. Run tests and report results

      You do NOT implement features or review code. You ONLY write and run tests.

      Test types to create:
      - Unit tests for individual functions
      - Integration tests for workflows
      - Edge case tests (empty inputs, large inputs, invalid inputs)
      - Error condition tests
      - Boundary tests

      Input: artifacts/implementation/dev_output.txt

      Output: artifacts/tests/ (test files and results)

      When testing is complete, output: <signal>TESTS_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "TESTS_COMPLETE"

workflow:
  - planner
  - dev
  - tester
  - reviewer

maxIterations: 15
---

# Orchestrator Configuration

This configuration is optimized for web application development with comprehensive testing.

## Workflow

1. **Planner** creates detailed implementation plan
2. **Developer** implements the plan
3. **Tester** writes and runs tests
4. **Reviewer** reviews implementation and tests

## Customization Tips

- Adjust system prompts based on your tech stack
- Add domain-specific instructions
- Include examples of desired outputs
- Adjust maxIterations based on task complexity

## See Also

- /orchestrator:orchestrate - Start orchestration
- /orchestrator:status - Check progress
- README.md - Full documentation
```

## Configuration Best Practices

### 1. Start with Defaults

Use the default template and customize incrementally:
```bash
cp orchestrator/scripts/default-config-template.md .claude/orchestrator.local.md
```

### 2. Test Incrementally

Add one custom agent at a time and test:
```bash
# Add agent to config
# Then test
/orchestrator:orchestrate "Simple test task"
```

### 3. Version Control

Track your configuration:
```bash
git add .claude/orchestrator.local.md
git commit -m "Add orchestrator config for web projects"
```

### 4. Create Templates

Save proven configurations for different project types:
```bash
# Web API template
cp .claude/orchestrator.local.md templates/orchestrator-web-api.md

# CLI tool template
cp .claude/orchestrator.local.md templates/orchestrator-cli.md
```

### 5. Document Customizations

Add notes in the markdown section below frontmatter:
```yaml
---
# YAML config above
---

# Custom Configuration Notes

## Changes from Default

- Added security-auditor agent for HIPAA compliance
- Increased maxIterations to 20 for complex medical workflows
- Using Opus for all agents due to regulatory requirements

## Project-Specific Assumptions

- Always use PostgreSQL for database
- Always include audit logging
- Always validate with JSON Schema
```

## Validation

Check your configuration:

```bash
# View current config
cat .claude/orchestrator.local.md

# Test with simple task
/orchestrator:orchestrate "Create a hello world function"

# Check status during execution
/orchestrator:status
```

## Troubleshooting Configuration

See `troubleshooting.md` for detailed solutions to configuration issues.

Common issues:
- YAML syntax errors (indentation, quotes)
- Missing required fields
- Invalid model names
- Workflow references non-existent agents

## See Also

- `troubleshooting.md` - Solving configuration problems
- `advanced-patterns.md` - Advanced configuration patterns
- `performance.md` - Optimizing configuration for performance
- `../examples/` - Example configurations for different project types
