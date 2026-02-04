# Performance and Cost Considerations

Understanding the performance characteristics and cost implications of orchestrator usage.

## Token Usage

Each agent invocation consumes tokens similar to a regular Claude conversation. The total token usage depends on:

- **Number of agents**: More agents = more invocations
- **Iteration count**: More review cycles = more invocations
- **System prompt length**: Longer prompts consume more tokens
- **Context size**: Larger artifacts passed between agents increase token usage
- **Agent responses**: Detailed outputs consume more tokens

### Optimization Strategies

**1. Be Specific in Task Prompts**

Clear, detailed prompts reduce iterations:

```bash
# Good - reduces back-and-forth
/orchestrator:orchestrate "Build REST API with endpoints X, Y, Z using framework A, database B, tests with C"

# Poor - may require clarification iterations
/orchestrator:orchestrate "Build an API"
```

**2. Use Appropriate Models**

Configure different models for different agents:

```yaml
agents:
  planner:
    model: "claude-sonnet-4-5-20250929"  # Complex planning

  dev:
    model: "claude-sonnet-4-5-20250929"  # Complex implementation

  simple-validator:
    model: "claude-haiku-4-0-20250107"   # Simple validation tasks
```

Haiku is faster and cheaper for straightforward tasks.

**3. Keep System Prompts Focused**

Concise system prompts reduce token usage:

```yaml
# Good - focused and concise
systemPrompt: |
  You are a code reviewer. Your job is to:
  1. Verify implementation matches plan
  2. Check code quality
  3. Identify bugs
  Output JSON with approved, issues, suggestions.

# Less efficient - too verbose
systemPrompt: |
  You are a highly experienced senior code reviewer with 20 years of experience...
  [hundreds of lines of instructions and examples]
```

**4. Limit Artifact Size**

Keep artifacts focused:
- Don't include full codebase dumps in artifacts
- Reference files by path rather than including full content
- Use summaries where possible

**5. Set Reasonable Max Iterations**

```yaml
maxIterations: 10  # Good for most tasks
# maxIterations: 50  # Usually excessive
```

## Execution Time

Orchestration takes significantly longer than direct implementation because:

1. **Sequential agent execution**: Each agent waits for the previous to complete
2. **Multiple API calls**: Each agent invocation is a separate API call
3. **Iteration loops**: Review/fix cycles add time

### Time Estimates

**Simple task** (calculator function):
- Agents: Planner → Dev → Reviewer
- Iterations: 1-2
- Time: 2-5 minutes

**Medium task** (REST API with 5 endpoints):
- Agents: Planner → Dev → Reviewer
- Iterations: 2-4
- Time: 10-20 minutes

**Complex task** (Full application with frontend/backend):
- Agents: Planner → Designer → Frontend Dev → Backend Dev → Tester → Reviewer
- Iterations: 3-6
- Time: 30-90 minutes

### When to Use Orchestrator

**Use orchestrator when**:
- Quality matters more than speed
- Task benefits from specialized roles
- Iterative refinement improves results
- You can walk away and check back later

**Use direct Claude when**:
- Need immediate results
- Simple, straightforward task
- One-time operation
- Interactive guidance needed throughout

## Cost Estimation

Approximate token costs for different task types:

### Simple Task
- **Agents**: 3 (planner, dev, reviewer)
- **Iterations**: 2
- **Total invocations**: ~5
- **Approximate cost**: Similar to 5 regular conversations
- **Use case**: Simple functions, small scripts, basic configurations

### Medium Task
- **Agents**: 3-4
- **Iterations**: 3-4
- **Total invocations**: ~12-15
- **Approximate cost**: Similar to 12-15 regular conversations
- **Use case**: REST APIs, CLI tools, module refactoring

### Complex Task
- **Agents**: 5-7
- **Iterations**: 4-6
- **Total invocations**: ~20-30
- **Approximate cost**: Similar to 20-30 regular conversations
- **Use case**: Full applications, large refactoring, comprehensive testing

### Cost-Saving Tips

1. **Batch related changes**: Group similar tasks into one orchestration rather than multiple small ones

2. **Reuse configurations**: Save proven agent configurations for similar projects

3. **Test with simple tasks first**: Validate your workflow before running on large projects

4. **Monitor progress**: Use `/orchestrator:status` to check if orchestration is making progress or spinning

5. **Set conservative max iterations**: Prevent runaway costs from impossible tasks

6. **Start with fewer agents**: Begin with planner/dev/reviewer, add others only if needed

## Performance Metrics

Track these metrics to optimize your usage:

### Iteration Efficiency

```
Approval Rate = (Approved on First Review / Total Tasks) × 100%
```

**Target**: 40-60% approval on first review iteration

If much lower:
- Task prompts may be unclear
- Acceptance criteria too strict
- System prompts need refinement

### Average Iterations per Task

```
Average Iterations = Total Iterations / Tasks Completed
```

**Target**: 2-4 iterations for most tasks

If much higher:
- Break tasks into smaller chunks
- Improve task prompt specificity
- Review reviewer acceptance criteria

### Agent Utilization

Track which agents run most often:
- High planner usage: Good - planning is valuable
- High reviewer rejection rate: May indicate dev prompt issues
- Unused custom agents: Consider removing from workflow

## Scaling Considerations

### For Large Projects

1. **Multi-phase approach**: Break into multiple orchestration sessions
2. **Parallel execution**: Use parallel workflows for independent components
3. **Incremental delivery**: Get partial results rather than waiting for full completion
4. **Checkpoint frequently**: Review artifacts between iterations

### For Teams

1. **Shared configurations**: Standardize agent definitions across team
2. **Configuration templates**: Create templates for common project types
3. **Best practices documentation**: Document what works for your use cases
4. **Monitor costs**: Track orchestration usage across team

## Comparison: Orchestrator vs Direct Claude

| Aspect | Orchestrator | Direct Claude |
|--------|--------------|---------------|
| **Speed** | Slower (minutes to hours) | Faster (real-time) |
| **Cost** | Higher (multiple invocations) | Lower (single conversation) |
| **Quality** | Higher (specialized agents, review loops) | Variable (depends on single interaction) |
| **Autonomy** | High (can walk away) | Low (requires continuous interaction) |
| **Complexity** | Handles complex tasks well | Better for simple tasks |
| **Iteration** | Automatic review/refinement | Manual iteration required |
| **Best for** | Greenfield projects, refactoring, quality-critical work | Quick fixes, exploration, prototyping |

## Optimization Checklist

Before starting orchestration:

- [ ] Task prompt is specific and detailed
- [ ] Acceptance criteria are clear
- [ ] Appropriate agents selected (not overengineered)
- [ ] System prompts are focused and concise
- [ ] Max iterations set reasonably (10-15 for most tasks)
- [ ] Using appropriate models (Sonnet for complex, Haiku for simple)
- [ ] Artifacts directory is clean from previous runs
- [ ] You have time to monitor progress or can check back later

## Monitoring Performance

Track orchestration performance:

```bash
# Check how long an orchestration took
ls -lt .claude/orchestrator/artifacts/

# Review iteration count
cat .claude/orchestrator/artifacts/status.json

# Check artifact sizes
du -sh .claude/orchestrator/artifacts/*
```

Analyze patterns:
- Which tasks complete quickly vs slowly?
- Which agents contribute most to success?
- Where do review cycles get stuck?

Use insights to refine your orchestration approach over time.

## See Also

- `advanced-patterns.md` - Advanced workflows and customization
- `configuration.md` - Agent configuration options
- `troubleshooting.md` - Common issues and solutions
