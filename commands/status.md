---
description: "Check orchestration status and list all plans"
argument-hint: "[PLAN_ID]"
allowed-tools: ["Bash", "Read"]
---

# Status Command

Check the status of orchestrations and list all plans.

## Step 1: List All Plans

First, list all orchestration plans:

```!
ls -1 .claude/orchestrator/artifacts/ 2>/dev/null || echo "NO_PLANS"
```

For each plan found, check its status by reading the status.json file.

## Step 2: Get Plan Details

For each plan directory, use the Read tool to read:
- `.claude/orchestrator/artifacts/[plan-id]/status.json`

Extract from status.json:
- `running` - is it currently running?
- `approved` - was it approved?
- `iteration` - current/final iteration
- `maxIterations` - max allowed iterations

## Step 3: Display Plan List

Show a summary table of all plans:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
All Orchestration Plans
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Plan ID                              Status         Iteration
─────────────────────────────────────────────────────────────
auth-feature-20260205-143025         ✓ Approved     3/10
cube-sphere-20260205-131337          ⏸ Stopped      5/10
api-refactor-20260204-091500         ▶ Running      2/10

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Status icons:
- ✓ Approved - orchestration completed successfully
- ⏸ Stopped - orchestration stopped (can be resumed)
- ▶ Running - orchestration currently in progress
- ? Unknown - no status file found

## Step 4: Show Current Plan Details

Check the current active plan:

```!
cat .claude/orchestrator/current-plan 2>/dev/null || echo "NO_CURRENT_PLAN"
```

If an argument (PLAN_ID) was provided, show details for that plan instead.

### Read Detailed Status

For the selected plan, use Read tool on:
- `.claude/orchestrator/artifacts/[PLAN_ID]/status.json`
- `.claude/orchestrator/artifacts/[PLAN_ID]/plan.json` (for original task)
- `.claude/orchestrator/artifacts/[PLAN_ID]/review.json` (for review feedback)

### Display Detailed View

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Plan Details: [PLAN_ID]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Status: [✓ Approved / ⏸ Stopped / ▶ Running]
Iteration: [X] / [MAX]
Phase: [Planning / Development / Review]

Original Task:
  [task description from plan.json]

Latest Review:
  Summary: [summary from review.json]
  Approved: [yes/no]
  Issues: [count]

Artifacts:
  [✓/✗] plan.json
  [✓/✗] implementation/dev_output.txt
  [✓/✗] review.json
  [✓/✗] status.json

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Step 5: Show Available Actions

Based on the plan's status, show relevant next steps:

**If Approved:**
```
Next steps:
- Review implementation: .claude/orchestrator/artifacts/[PLAN_ID]/implementation/
- Start new orchestration: /orchestrator:orchestrate "new task"
```

**If Stopped (not approved):**
```
Next steps:
- Resume this plan: /orchestrator:resume [PLAN_ID]
- View review feedback: Read .claude/orchestrator/artifacts/[PLAN_ID]/review.json
- Start fresh: /orchestrator:orchestrate "new task"
```

**If Running:**
```
This orchestration is currently in progress.
Wait for completion or check back later.
```

**If No Plans:**
```
No orchestration plans found.

To start orchestration:
  /orchestrator:orchestrate "Your task description"

To configure agents:
  /orchestrator:configure
```

## Check Artifacts

List files in the plan's artifact directory:

```!
PLAN_ID=$(cat .claude/orchestrator/current-plan 2>/dev/null)
test -n "$PLAN_ID" && ls -la ".claude/orchestrator/artifacts/$PLAN_ID/" 2>/dev/null || echo "No current plan"
```

## Usage Examples

- `/orchestrator:status` - List all plans, show current plan details
- `/orchestrator:status auth-feature-20260205` - Show details for specific plan
