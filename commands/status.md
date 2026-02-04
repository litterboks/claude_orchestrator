---
description: "Check current orchestration status"
argument-hint: ""
allowed-tools: ["Bash", "Read"]
---

# Status Command

Check the current status of orchestrator operations.

## Read Status Artifact

The orchestrator maintains a status file that gets updated by agents:

```!
cat .claude/orchestrator/artifacts/status.json 2>/dev/null || echo '{"status":"No active orchestration"}'
```

## Parse and Display Status

Based on the status.json content, display:

1. **Current State**:
   - Is orchestration running?
   - Which iteration (e.g., "Iteration 3 of 10")
   - Which agent is currently active

2. **Progress Summary**:
   - What has been completed so far
   - Current phase (Planning, Development, Review)
   - Last action taken

3. **Recent Events** (if available):
   - Last agent completion
   - Review feedback summary
   - Any issues or blockers

## Status JSON Format

The status.json file contains:

```json
{
  "running": true,
  "iteration": 3,
  "maxIterations": 10,
  "currentAgent": "dev",
  "phase": "Development",
  "summary": "Implementing REST API endpoints based on review feedback",
  "events": [
    {
      "timestamp": "2024-02-04T22:30:00Z",
      "agent": "reviewer",
      "event": "Review rejected - missing input validation"
    },
    {
      "timestamp": "2024-02-04T22:25:00Z",
      "agent": "dev",
      "event": "Completed initial implementation"
    }
  ]
}
```

## Display Format

Present the information clearly:

```
Orchestration Status
━━━━━━━━━━━━━━━━━━━━

Status: Running
Iteration: 3 / 10
Current Agent: Developer
Phase: Development

Summary:
Implementing REST API endpoints based on review feedback

Recent Events:
• [22:30] Reviewer: Review rejected - missing input validation
• [22:25] Developer: Completed initial implementation

Artifacts: .claude/orchestrator/artifacts/
```

## If No Active Orchestration

If status.json doesn't exist or shows no active orchestration:

```
No active orchestration

To start orchestration, use:
  /orchestrator:orchestrate "Your task description"

To configure agents:
  /orchestrator:configure
```

## Additional Checks

You can also check:

```!
# List artifacts created
ls -lh .claude/orchestrator/artifacts/ 2>/dev/null

# Show last modification times to gauge activity
find .claude/orchestrator/artifacts -type f -exec ls -lht {} + 2>/dev/null | head -5
```
