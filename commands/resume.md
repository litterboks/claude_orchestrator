---
description: "Resume a stopped orchestration"
argument-hint: "PLAN_ID"
allowed-tools: ["Task", "Read", "Write", "Bash", "AskUserQuestion"]
---

# Resume Command

Resume a previously stopped orchestration from where it left off.

## Step 1: Identify the Plan

If a PLAN_ID argument was provided, use that. Otherwise, list available plans.

### List Available Plans

```!
echo "=== Available Plans ==="
ls -1 .claude/orchestrator/artifacts/ 2>/dev/null || echo "NO_PLANS"
```

If no PLAN_ID was provided and multiple plans exist, use **AskUserQuestion** to let the user select.

## Step 2: Validate the Plan Exists

Check that the plan directory exists:

```!
test -d ".claude/orchestrator/artifacts/$ARGUMENTS" && echo "PLAN_EXISTS=true" || echo "PLAN_EXISTS=false"
```

If the plan doesn't exist, show an error and list available plans.

## Step 3: Analyze Current State

Even if status.json doesn't exist, we can determine state from artifacts.

Check which artifacts exist for the plan:

```!
PLAN_ID="$ARGUMENTS"
echo "Checking artifacts for: $PLAN_ID"
test -f ".claude/orchestrator/artifacts/$PLAN_ID/plan.json" && echo "HAS_PLAN=true" || echo "HAS_PLAN=false"
test -f ".claude/orchestrator/artifacts/$PLAN_ID/implementation/dev_output.txt" && echo "HAS_DEV_OUTPUT=true" || echo "HAS_DEV_OUTPUT=false"
test -f ".claude/orchestrator/artifacts/$PLAN_ID/review.json" && echo "HAS_REVIEW=true" || echo "HAS_REVIEW=false"
test -f ".claude/orchestrator/artifacts/$PLAN_ID/status.json" && echo "HAS_STATUS=true" || echo "HAS_STATUS=false"
```

### Determine Resume Point

Based on existing artifacts:

| Has Plan | Has Dev Output | Has Review | Resume From |
|----------|---------------|------------|-------------|
| No       | -             | -          | Cannot resume - no plan |
| Yes      | No            | -          | Development (iteration 1) |
| Yes      | Yes           | No         | Review |
| Yes      | Yes           | Yes (not approved) | Development (next iteration) |
| Yes      | Yes           | Yes (approved) | Already complete |

### Read Existing Artifacts

Use the Read tool to examine:
- `.claude/orchestrator/artifacts/[PLAN_ID]/plan.json` - Get the task and plan
- `.claude/orchestrator/artifacts/[PLAN_ID]/review.json` - Get review feedback (if exists)
- `.claude/orchestrator/artifacts/[PLAN_ID]/status.json` - Get iteration count (if exists)

If status.json doesn't exist, create one based on artifact analysis.

## Step 4: Create/Update Status File

If status.json is missing, create it using the Write tool:

Write to `.claude/orchestrator/artifacts/[PLAN_ID]/status.json`:
```json
{
  "running": true,
  "approved": false,
  "iteration": [DETERMINED_FROM_ARTIFACTS],
  "maxIterations": 10,
  "currentAgent": "[NEXT_AGENT]",
  "phase": "[Development/Review]",
  "task": "[FROM_PLAN_JSON_IF_AVAILABLE]",
  "resumedAt": "[CURRENT_TIMESTAMP]",
  "events": []
}
```

## Step 5: Set as Current Plan

```!
echo "$ARGUMENTS" > .claude/orchestrator/current-plan
echo "Set current plan to: $ARGUMENTS"
```

## Step 6: Display Resume Information

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Resuming Orchestration
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Plan ID: [PLAN_ID]
Resuming from: Iteration [X]
Next agent: [dev/reviewer]

Existing artifacts:
  [✓/✗] plan.json
  [✓/✗] implementation/dev_output.txt
  [✓/✗] review.json

[If review exists and not approved:]
Review feedback to address:
  [summary from review.json]
  Issues: [list issues]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Step 7: Execute Remaining Workflow

Read the max iterations from config:

```!
grep "maxIterations:" .claude/orchestrator.local.md 2>/dev/null || echo "maxIterations: 10"
```

### Resume the Loop

Continue from the determined point:

**If resuming at Development:**

Use the Task tool to invoke the **dev** agent:
- Read the local agent file first: `.claude/orchestrator/agents/dev.md` (if exists) or use plugin default
- **Prompt**: Based on whether there's existing review feedback:
  - First dev run: "Implement the solution according to the plan at .claude/orchestrator/artifacts/[PLAN_ID]/plan.json"
  - After review: "Fix the issues from .claude/orchestrator/artifacts/[PLAN_ID]/review.json and update the implementation"

**If resuming at Review:**

Use the Task tool to invoke the **reviewer** agent:
- Read the local agent file first: `.claude/orchestrator/agents/reviewer.md` (if exists) or use plugin default
- **Prompt**: "Review the implementation at .claude/orchestrator/artifacts/[PLAN_ID]/implementation/ against the plan at .claude/orchestrator/artifacts/[PLAN_ID]/plan.json"

### After Each Agent

Check results:

1. After dev: Proceed to reviewer
2. After reviewer: Check if approved
   - Read `.claude/orchestrator/artifacts/[PLAN_ID]/review.json`
   - If `"approved": true` → Complete, stop loop
   - If not approved → Increment iteration, continue to dev

### Update Status

After each agent completes, update status.json with:
- Current iteration
- Current agent/phase
- Add event to events array

## Step 8: Completion

When done (approved or max iterations), display:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Orchestration Complete
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Plan ID: [PLAN_ID]
Status: [✓ Approved / ⚠ Max Iterations Reached]
Total Iterations: [X]

[If approved]
The implementation has been approved!
Review: .claude/orchestrator/artifacts/[PLAN_ID]/implementation/

[If not approved]
Max iterations reached without approval.
Check review feedback: .claude/orchestrator/artifacts/[PLAN_ID]/review.json

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Update status.json with `"running": false` and final state.

## Usage Examples

- `/orchestrator:resume` - List plans and choose one
- `/orchestrator:resume my-feature-20260205` - Resume specific plan
