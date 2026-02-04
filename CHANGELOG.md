# Changelog

## [0.2.0] - 2026-02-04

### Added
- **Per-agent model configuration**: Each agent can now use a different Claude model
- Model conversion logic in `run-agent.sh` to map full model IDs to Claude CLI flags
- Documentation for model selection best practices in README.md

### Changed
- **Default planner model**: Changed from Sonnet to Opus for better planning quality
  - Planner: `claude-opus-4-5-20251101` (Opus)
  - Developer: `claude-sonnet-4-5-20250929` (Sonnet)
  - Reviewer: `claude-sonnet-4-5-20250929` (Sonnet)
- Updated `configure-agents.sh` wizard to use Opus as default for planner
- Updated `default-config-template.md` with model selection guidance

### Technical Details

The `run-agent.sh` script now:
1. Extracts the `model` field from agent configuration
2. Converts full model IDs (e.g., `claude-opus-4-5-20251101`) to CLI flags (`--model opus`)
3. Passes the model flag to the Claude CLI when invoking agents
4. Displays which model is being used for each agent invocation

### Recommended Configuration

```yaml
agents:
  planner:
    model: "claude-opus-4-5-20251101"    # Complex reasoning & planning
  dev:
    model: "claude-sonnet-4-5-20250929"  # Balanced implementation
  reviewer:
    model: "claude-sonnet-4-5-20250929"  # Code review
```

This optimizes for quality in planning while maintaining cost-effectiveness for execution.

## [0.1.0] - 2026-02-04

### Added
- Initial release of orchestrator plugin
- Three default agents: Planner, Developer, Reviewer
- Interactive configuration wizard
- Skills: orchestrator-usage, multi-agent-patterns
- Commands: orchestrate, configure, status
- Iterative workflow with feedback loops
- File-based agent communication via artifacts
