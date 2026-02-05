#!/usr/bin/env bash
#
# configure-agents.sh - Interactive wizard to configure orchestrator agents
#
# Usage: configure-agents.sh [--check|--interactive]
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE=".claude/orchestrator.local.md"
AGENTS_DIR=".claude/orchestrator/agents"

# Check if configuration exists
check_config() {
  if [[ -f "$CONFIG_FILE" ]]; then
    echo "Configuration exists at: $CONFIG_FILE"
    echo ""
    echo "Current configuration:"
    head -50 "$CONFIG_FILE"
    return 0
  else
    echo "No configuration found at: $CONFIG_FILE"
    return 1
  fi
}

# Get user input with default value
prompt_with_default() {
  local prompt="$1"
  local default="$2"
  local result

  read -p "${prompt} [${default}]: " result
  echo "${result:-$default}"
}

# Confirm yes/no with default
confirm() {
  local prompt="$1"
  local default="${2:-y}"
  local result

  if [[ "$default" == "y" ]]; then
    read -p "${prompt} [Y/n]: " result
    result="${result:-y}"
  else
    read -p "${prompt} [y/N]: " result
    result="${result:-n}"
  fi

  [[ "$result" =~ ^[Yy] ]]
}

# Copy agent template files to project folder
copy_agent_templates() {
  local source_dir="${SCRIPT_DIR}/../agents"
  local dest_dir=".claude/orchestrator/agents"

  echo ""
  echo "=== Copying Agent Templates ==="
  echo ""

  mkdir -p "$dest_dir"

  for agent_file in "$source_dir"/*.md; do
    if [[ -f "$agent_file" ]]; then
      local filename=$(basename "$agent_file")
      local dest_file="$dest_dir/$filename"

      if [[ -f "$dest_file" ]]; then
        echo "  ⚠ $filename already exists (skipping)"
      else
        cp "$agent_file" "$dest_file"
        echo "  ✓ Copied $filename"
      fi
    fi
  done

  echo ""
  echo "Agent templates copied to: $dest_dir"
  echo "You can customize these files to modify agent behavior for this project."
}

# Interactive configuration wizard
interactive_configure() {
  echo "========================================"
  echo "Orchestrator Configuration Wizard"
  echo "========================================"
  echo ""
  echo "This wizard will help you configure your multi-agent orchestrator."
  echo "Default values are provided for quick setup."
  echo ""

  # Copy agent templates to project folder
  copy_agent_templates

  # Check if config already exists
  if [[ -f "$CONFIG_FILE" ]]; then
    echo "⚠ Configuration already exists at: $CONFIG_FILE"
    if ! confirm "Do you want to reconfigure (this will backup the existing config)?"; then
      echo "Configuration cancelled."
      exit 0
    fi

    # Backup existing config
    BACKUP="${CONFIG_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
    cp "$CONFIG_FILE" "$BACKUP"
    echo "✓ Backed up existing config to: $BACKUP"
    echo ""
  fi

  # Basic settings
  echo "=== Basic Settings ==="
  MAX_ITERATIONS=$(prompt_with_default "Maximum iterations" "10")
  echo ""

  # Agent configuration
  echo "=== Agent Configuration ==="
  echo ""

  # Planner
  echo "--- Planner Agent ---"
  if confirm "Include Planner agent?" "y"; then
    PLANNER_MODEL=$(prompt_with_default "Planner model" "claude-opus-4-5-20251101")
    PLANNER_SIGNAL=$(prompt_with_default "Planner completion signal" "PLAN_COMPLETE")
    USE_PLANNER=true
  else
    USE_PLANNER=false
  fi
  echo ""

  # Developer
  echo "--- Developer Agent ---"
  if confirm "Include Developer agent?" "y"; then
    DEV_MODEL=$(prompt_with_default "Developer model" "claude-sonnet-4-5-20250929")
    DEV_SIGNAL=$(prompt_with_default "Developer completion signal" "IMPLEMENTATION_COMPLETE")
    USE_DEV=true
  else
    USE_DEV=false
  fi
  echo ""

  # Reviewer
  echo "--- Reviewer Agent ---"
  if confirm "Include Reviewer agent?" "y"; then
    REVIEWER_MODEL=$(prompt_with_default "Reviewer model" "claude-sonnet-4-5-20250929")
    REVIEWER_SIGNAL=$(prompt_with_default "Reviewer completion signal" "REVIEW_APPROVED")
    USE_REVIEWER=true
  else
    USE_REVIEWER=false
  fi
  echo ""

  # Custom agents
  echo "--- Custom Agents ---"
  CUSTOM_AGENTS=()
  if confirm "Add custom agents (tester, designer, etc.)?" "n"; then
    while true; do
      echo ""
      AGENT_NAME=$(prompt_with_default "Agent identifier (lowercase, e.g., 'tester')" "")
      if [[ -z "$AGENT_NAME" ]]; then
        break
      fi

      AGENT_ROLE=$(prompt_with_default "Agent role (e.g., 'Tester')" "${AGENT_NAME}")
      AGENT_MODEL=$(prompt_with_default "Agent model" "claude-sonnet-4-5-20250929")
      AGENT_SIGNAL=$(prompt_with_default "Completion signal" "$(echo ${AGENT_NAME} | tr '[:lower:]' '[:upper:]')_COMPLETE")

      CUSTOM_AGENTS+=("${AGENT_NAME}:${AGENT_ROLE}:${AGENT_MODEL}:${AGENT_SIGNAL}")

      if ! confirm "Add another custom agent?" "n"; then
        break
      fi
    done
  fi
  echo ""

  # Workflow configuration
  echo "=== Workflow Configuration ==="
  echo ""
  echo "Default workflow: planner → dev → reviewer"

  WORKFLOW="planner, dev, reviewer"
  if confirm "Customize workflow order?" "n"; then
    echo "Enter workflow as comma-separated agent names (e.g., 'planner,dev,tester,reviewer')"
    WORKFLOW=$(prompt_with_default "Workflow" "$WORKFLOW")
  fi
  echo ""

  # Parallel execution
  USE_PARALLEL=false
  if confirm "Enable parallel execution for any agents?" "n"; then
    USE_PARALLEL=true
    echo "Note: Configure parallel groups in the workflow (e.g., 'planner, parallel(frontend-dev,backend-dev), reviewer')"
  fi
  echo ""

  # Generate configuration file
  echo "=== Generating Configuration ==="
  echo ""

  mkdir -p "$(dirname "$CONFIG_FILE")"

  cat > "$CONFIG_FILE" << 'EOF'
---
agents:
EOF

  # Add planner
  if [[ "$USE_PLANNER" == "true" ]]; then
    cat >> "$CONFIG_FILE" << EOF
  planner:
    role: "Planner"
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

      When complete, output: <signal>${PLANNER_SIGNAL}</signal>
    model: "${PLANNER_MODEL}"
    completionSignal: "${PLANNER_SIGNAL}"

EOF
  fi

  # Add developer
  if [[ "$USE_DEV" == "true" ]]; then
    cat >> "$CONFIG_FILE" << EOF
  dev:
    role: "Developer"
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

      When complete, output: <signal>${DEV_SIGNAL}</signal>
    model: "${DEV_MODEL}"
    completionSignal: "${DEV_SIGNAL}"

EOF
  fi

  # Add reviewer
  if [[ "$USE_REVIEWER" == "true" ]]; then
    cat >> "$CONFIG_FILE" << EOF
  reviewer:
    role: "Reviewer"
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

      If approved, also output: <signal>${REVIEWER_SIGNAL}</signal>
    model: "${REVIEWER_MODEL}"
    completionSignal: "${REVIEWER_SIGNAL}"

EOF
  fi

  # Add custom agents
  for custom in "${CUSTOM_AGENTS[@]}"; do
    IFS=':' read -r name role model signal <<< "$custom"
    cat >> "$CONFIG_FILE" << EOF
  ${name}:
    role: "${role}"
    systemPrompt: |
      You are a ${role}. Define your specific responsibilities here.

      When complete, output: <signal>${signal}</signal>
    model: "${model}"
    completionSignal: "${signal}"

EOF
  done

  # Add workflow
  cat >> "$CONFIG_FILE" << EOF
workflow:
EOF

  IFS=',' read -ra WORKFLOW_AGENTS <<< "$WORKFLOW"
  for agent in "${WORKFLOW_AGENTS[@]}"; do
    agent=$(echo "$agent" | xargs)  # Trim whitespace
    echo "  - ${agent}" >> "$CONFIG_FILE"
  done

  # Add settings
  cat >> "$CONFIG_FILE" << EOF

maxIterations: ${MAX_ITERATIONS}
---

# Orchestrator Configuration

This file configures your multi-agent orchestrator.

## Agent Files

Agent behavior is defined in \`.claude/orchestrator/agents/\`:
- \`planner.md\` - Planning agent instructions
- \`dev.md\` - Developer agent instructions
- \`reviewer.md\` - Reviewer agent instructions

Edit these files to customize agent behavior for your project.

## Customization

Edit this file to:
- Add new agents
- Change workflow order
- Adjust max iterations
- Configure models and signals

## Agent Configuration

Each agent in this config file specifies:
- \`role\` - Display name
- \`model\` - Claude model to use
- \`completionSignal\` - Signal output when done
- \`systemPrompt\` - Fallback prompt (used if no agent file exists)

## Workflow

The workflow defines agent execution order. Agents run sequentially unless specified as parallel.

Example parallel execution:
\`\`\`yaml
workflow:
  - planner
  - parallel:
      - frontend-dev
      - backend-dev
  - reviewer
\`\`\`

## See Also

- /orchestrator:orchestrate - Start orchestration
- /orchestrator:status - Check status
- README.md - Full documentation
EOF

  echo "✓ Configuration saved to: $CONFIG_FILE"
  echo ""
  echo "=== Setup Complete ==="
  echo ""
  echo "Files created:"
  echo "  ✓ Configuration: $CONFIG_FILE"
  echo "  ✓ Agent templates: $AGENTS_DIR/"
  echo ""
  echo "To customize agent behavior for this project:"
  echo "  Edit files in $AGENTS_DIR/"
  echo ""
  echo "To start orchestration:"
  echo "  /orchestrator:orchestrate \"Your task description\""
  echo ""
  echo "To modify settings (max iterations, models, etc.):"
  echo "  Edit $CONFIG_FILE"
}

# Main script logic
case "${1:-}" in
  --check)
    check_config
    ;;
  --interactive)
    interactive_configure
    ;;
  *)
    echo "Usage: configure-agents.sh [--check|--interactive]"
    echo ""
    echo "Options:"
    echo "  --check        Check if configuration exists"
    echo "  --interactive  Run interactive configuration wizard"
    exit 1
    ;;
esac
