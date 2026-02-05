# Troubleshooting Orchestrator

Common issues and their solutions when using the orchestrator plugin.

## Orchestration Not Starting

### Issue
Error when running `/orchestrator:orchestrate`

### Symptoms
- "Configuration not found" error
- "No workflow defined" error
- Script fails immediately

### Solutions

**1. Check configuration exists**
```bash
cat .claude/orchestrator.local.md
```

If file doesn't exist:
```bash
/orchestrator:configure
```

**2. Verify configuration format**

Ensure YAML frontmatter is properly formatted:
- Must start with `---`
- Must end with `---`
- Proper indentation (2 spaces per level)
- Quoted strings for system prompts

**3. Check workflow is defined**
```yaml
workflow:
  - planner
  - dev
  - reviewer
```

Must have at least one agent in workflow.

**4. Verify Claude CLI accessible**
```bash
which claude    # On Unix/Mac
where claude    # On Windows
```

If not found, ensure Claude Code is installed and in PATH.

**5. Check directory permissions**
```bash
# Ensure you can create artifacts directory
mkdir -p .claude/orchestrator/artifacts
```

## Agents Not Producing Expected Output

### Issue
Agent outputs don't match expectations or are incomplete

### Symptoms
- Agent produces generic responses
- Implementation doesn't follow plan
- Review misses obvious issues

### Solutions

**1. Review agent system prompts**

Check the system prompt for the problematic agent:
```bash
grep -A 20 "  ${AGENT_NAME}:" .claude/orchestrator.local.md
```

Make prompts more specific:
```yaml
# Too generic
systemPrompt: "You are a developer. Write code."

# Better
systemPrompt: |
  You are a developer. Your job is to:
  1. Read the plan from artifacts/plan.json
  2. Implement exactly what the plan specifies
  3. Write clean, tested code
  4. Output code to artifacts/implementation/
```

**2. Check artifacts being passed**

Verify the agent is receiving the right context:
```bash
# Check what artifacts exist
ls -la .claude/orchestrator/artifacts/

# View specific artifact
cat .claude/orchestrator/artifacts/plan.json
```

**3. Add examples to system prompts**

Include example outputs in agent prompts:
```yaml
systemPrompt: |
  ...
  Example output:
  {
    "approved": true,
    "issues": [],
    "suggestions": ["Consider adding caching"]
  }
```

**4. Increase specificity in task prompt**

```bash
# Instead of
/orchestrator:orchestrate "Build an API"

# Use
/orchestrator:orchestrate "Build a REST API with POST /users (create), GET /users (list), GET /users/:id (get), PUT /users/:id (update), DELETE /users/:id (delete). Use Express.js, MongoDB, input validation with Joi, error handling middleware, and Jest tests."
```

**5. Check agent output directly**

View the raw agent output:
```bash
cat .claude/orchestrator/artifacts/.dev_result.txt
cat .claude/orchestrator/artifacts/.reviewer_result.txt
```

## Review Never Approves

### Issue
Reviewer keeps rejecting implementation, even after multiple iterations

### Symptoms
- Reaches max iterations without approval
- Review feedback seems unclear or contradictory
- Dev appears to fix issues but review still rejects

### Solutions

**1. Check review feedback**

Read the actual review to understand why:
```bash
cat .claude/orchestrator/artifacts/review.json
```

Look for patterns:
- Are issues actually being fixed?
- Is acceptance criteria too strict?
- Are there conflicting requirements?

**2. Review acceptance criteria**

Check if criteria in the plan are achievable:
```bash
cat .claude/orchestrator/artifacts/plan.json | grep -A 10 "acceptanceCriteria"
```

Consider if criteria are:
- Too vague or too specific
- Contradictory
- Beyond scope of the task

**3. Adjust reviewer system prompt**

Make approval criteria clearer:
```yaml
  reviewer:
    systemPrompt: |
      ...
      Approve if:
      - Implementation matches plan steps
      - No critical bugs
      - Basic error handling present
      - Code is readable

      Do NOT require:
      - Perfect optimization
      - Comprehensive edge case handling
      - Production-level polish
```

**4. Increase max iterations**

If progress is being made but needs more cycles:
```yaml
maxIterations: 20  # Increase from default 10
```

**5. Check for circular feedback**

If dev keeps making the same mistakes:
- Review dev system prompt
- Make dev prompt more explicit about reading review feedback
- Add examples of how to fix common issues

**6. Simplify the task**

Break into smaller, more focused sub-tasks:
```bash
# Instead of one large task
/orchestrator:orchestrate "Build complete user management system"

# Break into phases
/orchestrator:orchestrate "Phase 1: User registration and login endpoints only"
/orchestrator:orchestrate "Phase 2: User profile CRUD operations"
```

## Infinite Loops / Max Iterations Reached

### Issue
Orchestration hits max iterations without making progress

### Symptoms
- Same issues reported in every review
- Dev output doesn't change between iterations
- Status shows no progress

### Solutions

**1. Review iteration history**

Check what's happening in each iteration:
```bash
# View all agent result files
ls -lt .claude/orchestrator/artifacts/.*.txt

# Compare dev outputs between iterations
diff .claude/orchestrator/artifacts/.dev_result.txt.1 \
     .claude/orchestrator/artifacts/.dev_result.txt.2
```

**2. Check if task is achievable**

Is the task realistically completable?
- Too vague?
- Missing prerequisites?
- Technically impossible?

**3. Review the plan**

Maybe the plan itself is problematic:
```bash
cat .claude/orchestrator/artifacts/plan.json
```

If plan is bad:
- Delete it: `rm .claude/orchestrator/artifacts/plan.json`
- Run orchestration again with clearer task prompt
- Planner will regenerate on first iteration

**4. Add specificity to dev prompt**

Make the dev agent more focused on review feedback:
```yaml
  dev:
    systemPrompt: |
      CRITICAL: If artifacts/review.json exists, your PRIMARY job is to:
      1. Read each issue in review.json
      2. Fix EXACTLY those issues
      3. Do NOT make unrelated changes

      For each issue:
      - Understand the problem
      - Implement the suggested fix
      - Verify the fix addresses the issue
```

**5. Manually intervene**

Stop orchestration and check:
```bash
/orchestrator:status
```

Review artifacts, identify the problem, then:
- Fix the configuration
- Adjust the task prompt
- Restart orchestration

## Agents Hanging / "Waiting..." Status

### Issue
Agents show "Waiting..." status and never complete

### Symptoms
- Agent output shows "Waiting..." with a path (e.g., `Waiting…mkdir -p ...`)
- Agents appear stuck on file read/write operations
- Orchestration doesn't progress
- Multiple agents stalled at the same time

### Causes
This typically happens when spawned Claude agents are waiting for **permission prompts** that can't be answered because:
1. The orchestration is running non-interactively
2. The terminal window isn't focused
3. The user didn't notice the permission prompt in a different agent window

### Solutions

**1. Set permission mode in configuration**

Add `permissionMode` to each agent in `.claude/orchestrator.local.md`:
```yaml
agents:
  dev:
    role: "Developer"
    permissionMode: "bypassPermissions"  # Skip all permission checks
```

Permission modes:
- `bypassPermissions` (default) - Skip all permission checks for autonomous operation
- `acceptEdits` - Auto-approve file edits only (Bash commands still prompt)
- `dontAsk` - Approve safe operations, deny risky ones

**Important:** Orchestrator agents need `bypassPermissions` because they use Bash
commands (`find`, `ls`, `mkdir`) for file discovery. The `acceptEdits` mode only
covers Edit/Write tools, not Bash.

**2. Update plugin to latest version**

If you're using an older version, update to get the default `acceptEdits` mode:
```bash
cd ~/.claude/plugins/orchestrator
git pull
```

**3. Kill stuck processes and restart**

```bash
# Find stuck claude processes
ps aux | grep claude

# Kill if necessary
kill <pid>

# Clear stale state
rm -rf .claude/orchestrator/current-plan
```

**4. Pre-approve tools for specific agents**

Use `allowedTools` for fine-grained control:
```yaml
agents:
  dev:
    permissionMode: "acceptEdits"
    allowedTools: "Read,Write,Edit,Glob,Grep,Bash(npm:*),Bash(git:*)"
```

## Agent Questions Go Unanswered

### Issue
Agent asks a question but doesn't get a response

### Symptoms
- Agent output shows questions
- Next iteration doesn't reflect answers
- Progress stalls

### Solutions

**1. Monitor orchestration actively**

Stay present during orchestration to respond:
```bash
/orchestrator:orchestrate "Build feature X"
# Watch output, respond when questions appear
```

**2. Provide answers in task prompt upfront**

Anticipate questions and answer them in the initial prompt:
```bash
/orchestrator:orchestrate "Build REST API for todos.
Technology: Node.js with Express
Database: PostgreSQL with Prisma ORM
Authentication: JWT
Testing: Jest
Deployment: Docker containers"
```

**3. Add common clarifications to system prompts**

If agents often ask the same questions:
```yaml
  dev:
    systemPrompt: |
      ...
      Assumptions (use these if not specified in plan):
      - Use standard error handling patterns
      - Follow REST conventions
      - Implement basic input validation
      - Write unit tests for core logic
```

**4. Use configuration comments**

Add guidance in config file:
```yaml
# For todos app, assume:
# - MongoDB for database
# - Express.js for API
# - JWT for authentication
agents:
  dev:
    ...
```

## Configuration File Errors

### Issue
Configuration file has syntax errors or isn't being read

### Symptoms
- "Invalid YAML" errors
- Agents not found
- Workflow not recognized

### Solutions

**1. Validate YAML syntax**

Check for common YAML issues:
- Consistent indentation (2 spaces)
- No tabs (use spaces only)
- Quoted strings with special characters
- Proper list syntax

**2. Check frontmatter delimiters**

Must have opening and closing `---`:
```yaml
---
agents:
  planner:
    ...
---

# Content after frontmatter
```

**3. Use the default template**

Start from a known-good configuration:
```bash
cp orchestrator/scripts/default-config-template.md .claude/orchestrator.local.md
```

**4. Verify file location**

Must be at:
```
.claude/orchestrator.local.md
```

Not:
```
.claude/orchestrator/orchestrator.local.md  # Wrong
orchestrator.local.md                        # Wrong
```

**5. Check multiline strings**

System prompts must use pipe syntax:
```yaml
# Correct
systemPrompt: |
  Line 1
  Line 2

# Wrong
systemPrompt: "Line 1
Line 2"
```

## Artifacts Not Created or Empty

### Issue
Expected artifacts are missing or have no content

### Symptoms
- `plan.json` doesn't exist
- `review.json` is empty
- Implementation directory is empty

### Solutions

**1. Check agent completion**

View agent outputs to see if they completed:
```bash
cat .claude/orchestrator/artifacts/.planner_result.txt
```

**2. Verify JSON extraction**

Agent may produce JSON but extraction fails:
- Check for markdown code blocks: ```json
- Verify proper JSON format
- Look for completion signals

**3. Review agent output manually**

If automatic extraction fails, manually extract:
```bash
# View raw output
cat .claude/orchestrator/artifacts/.planner_result.txt

# Manually save relevant JSON to plan.json
```

**4. Improve agent prompt for structured output**

Make JSON output requirements explicit:
```yaml
systemPrompt: |
  ...
  Output format (MUST be valid JSON in code block):
  ```json
  {
    "field1": "value",
    "field2": "value"
  }
  ```
```

## Performance Issues

### Issue
Orchestration is very slow or expensive

### Symptoms
- Each agent takes several minutes
- High token usage
- Long wait times

### Solutions

See `references/performance.md` for detailed optimization strategies:

**Quick fixes:**
1. Use more specific task prompts
2. Reduce system prompt verbosity
3. Use Haiku model for simple agents
4. Set lower max iterations
5. Break large tasks into phases

## Claude CLI Issues

### Issue
Claude CLI not working or not found

### Symptoms
- "command not found: claude"
- Authentication errors
- Connection timeouts

### Solutions

**1. Verify Claude Code installed**
```bash
claude --version
```

**2. Check authentication**
```bash
# Re-authenticate if needed
claude auth login
```

**3. Test Claude CLI directly**
```bash
echo "Say hello" | claude
```

**4. Check PATH**
```bash
echo $PATH  # Verify claude is in PATH
```

**5. Reinstall if necessary**

Follow Claude Code installation instructions.

## Getting Help

If issues persist:

1. **Check status**: `/orchestrator:status`
2. **Review artifacts**: `.claude/orchestrator/artifacts/`
3. **Read agent outputs**: `.claude/orchestrator/artifacts/.*.txt`
4. **Check configuration**: `.claude/orchestrator.local.md`
5. **Validate with simple task**: Test with a minimal example
6. **Check plugin documentation**: README.md in plugin directory

## Common Error Messages

### "Configuration not found"
- Run `/orchestrator:configure` to create configuration

### "Agent not found in configuration"
- Check agent name in workflow matches agent definition
- Verify YAML syntax in configuration

### "No workflow defined"
- Add workflow section to configuration
- Ensure proper YAML list syntax

### "Artifacts directory permission denied"
- Check write permissions for `.claude/` directory
- Try: `mkdir -p .claude/orchestrator/artifacts`

### "Max iterations reached"
- Task may be too complex - break it down
- Review feedback loops are converging?
- Consider increasing maxIterations

## Debug Mode

Enable verbose logging:

```bash
# Add to configuration
maxIterations: 10
debugMode: true  # If supported
```

Check script outputs:
```bash
bash -x orchestrator/scripts/orchestrator.sh "task"
```

## See Also

- `configuration.md` - Configuration options and syntax
- `performance.md` - Performance optimization
- `advanced-patterns.md` - Advanced usage patterns
- `../examples/` - Working examples to reference
