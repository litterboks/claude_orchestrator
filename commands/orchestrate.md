---
description: "Start multi-agent orchestration with a task"
argument-hint: "TASK_DESCRIPTION"
allowed-tools: ["Task", "Read", "Write", "Bash"]
---

# Orchestrate Command

Start multi-agent orchestration where specialized agents (Planner, Developer, Reviewer) collaborate on a task through iterative refinement.

## Overview

The orchestration process:
1. **Planner** creates an implementation plan (iteration 1 only)
2. **Developer** implements according to the plan
3. **Reviewer** reviews and either approves or provides feedback
4. If not approved, loop back to Developer with feedback
5. Continue until approved or max iterations reached

## Setup

First, ensure artifacts directory exists:

```!
mkdir -p .claude/orchestrator/artifacts/implementation
```

Then read the configuration to get max iterations:

```!
grep "maxIterations:" .claude/orchestrator.local.md || echo "maxIterations: 10"
```

(Use the value shown, or default to 10 if not found)

## Orchestration Loop

Execute this workflow:

### Iteration 1: Planning Phase

Use the Task tool to invoke the **planner** agent:

**Agent**: `planner` (from `${CLAUDE_PLUGIN_ROOT}/agents/planner.md`)
**Prompt**: Pass the user's task from `$ARGUMENTS`

The planner will create `.claude/orchestrator/artifacts/plan.json`.

After planner completes, verify the plan was created:
```!
test -f .claude/orchestrator/artifacts/plan.json && echo "✓ Plan created" || echo "✗ Plan missing"
```

### Iterations 1-N: Development & Review Loop

For each iteration (up to maxIterations):

#### Step 1: Development

Use the Task tool to invoke the **dev** agent:

**Agent**: `dev` (from `${CLAUDE_PLUGIN_ROOT}/agents/dev.md`)
**Prompt**:
- If iteration 1: "Implement the solution according to the plan at .claude/orchestrator/artifacts/plan.json"
- If iteration > 1: "Fix the issues identified in .claude/orchestrator/artifacts/review.json and re-implement"

The dev agent will:
- Read `.claude/orchestrator/artifacts/plan.json`
- Read `.claude/orchestrator/artifacts/review.json` (if exists)
- Create `.claude/orchestrator/artifacts/implementation/dev_output.txt`

#### Step 2: Review

Use the Task tool to invoke the **reviewer** agent:

**Agent**: `reviewer` (from `${CLAUDE_PLUGIN_ROOT}/agents/reviewer.md`)
**Prompt**: "Review the implementation at .claude/orchestrator/artifacts/implementation/dev_output.txt against the plan at .claude/orchestrator/artifacts/plan.json"

The reviewer will create `.claude/orchestrator/artifacts/review.json`.

#### Step 3: Check Approval

Read the review file to check if approved:

Use Read tool on `.claude/orchestrator/artifacts/review.json`

Check if it contains `"approved": true` AND the reviewer agent output contained `<signal>REVIEW_APPROVED</signal>`.

**If approved**:
- Display success message
- Show iteration count
- Show artifact locations
- STOP orchestration

**If not approved**:
- Display iteration number and status
- Show brief summary of issues from review.json
- Continue to next iteration (back to Step 1: Development)

### Maximum Iterations

If max iterations is reached without approval:
- Display warning message
- Show total iterations completed
- Show artifact locations
- Note that review was not approved
- Suggest reviewing artifacts manually or adjusting task/criteria

## Progress Tracking

During orchestration, show:

```
🔄 Iteration X / [MAX]

Phase: [Planning|Development|Review]
Status: [In Progress|Complete|Approved|Needs Fixes]

Current Step:
- [What agent is running]
- [What it's doing]
```

## Completion Summary

When orchestration completes (approved or max iterations), display:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Orchestration Complete
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Task: [original task]
Status: [✓ Approved | ⚠ Max Iterations Reached]
Iterations: X / [MAX]

Artifacts Created:
✓ Plan: .claude/orchestrator/artifacts/plan.json
✓ Implementation: .claude/orchestrator/artifacts/implementation/dev_output.txt
✓ Review: .claude/orchestrator/artifacts/review.json

[If approved]
The implementation has been approved and is ready to use.

[If max iterations]
Review was not approved after X iterations. Check artifacts for details.
Suggestions:
- Review .claude/orchestrator/artifacts/review.json for issues
- Consider breaking the task into smaller parts
- Adjust acceptance criteria if too strict

Next Steps:
- Review artifacts in .claude/orchestrator/artifacts/
- Use /orchestrator:status for current state
- Implement the code from dev_output.txt in your project
```

## Implementation Notes

- The Task tool spawns agents as separate processes
- Agents communicate via artifact files (plan.json, review.json, dev_output.txt)
- Each iteration is independent - agents don't share memory
- File-based communication ensures clear handoffs between agents
- Iteration limit prevents infinite loops

## Error Handling

If any agent fails:
- Display the error message
- Show which agent failed
- Save partial results to artifacts
- Allow user to inspect and retry if desired

## Tips for Users

1. **Be specific** in task descriptions for better results
2. **Monitor progress** - agents show their work in real-time
3. **Check artifacts** between iterations to understand decisions
4. **Adjust max iterations** in config if needed (default: 10)
5. **Break down complex tasks** into multiple orchestration sessions

## See Also

- `/orchestrator:status` - Check current orchestration state
- `/orchestrator:configure` - Adjust agent configuration
- Skills: `orchestrator-usage`, `multi-agent-patterns`
