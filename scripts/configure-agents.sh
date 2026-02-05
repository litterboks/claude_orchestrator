#!/usr/bin/env bash
#
# configure-agents.sh - Interactive wizard to configure orchestrator agents
#
# Usage: configure-agents.sh [--check|--interactive|--upgrade]
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE=".claude/orchestrator.local.md"
AGENTS_DIR=".claude/orchestrator/agents"
TEMPLATE_FILE="${SCRIPT_DIR}/default-config-template.md"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

# Check if configuration exists
check_config() {
  if [[ -f "$CONFIG_FILE" ]]; then
    echo -e "${GREEN}✓${NC} Configuration exists at: $CONFIG_FILE"
    echo ""
    echo "Current configuration summary:"
    echo ""

    # Show agents
    echo -e "${BLUE}Agents:${NC}"
    grep -E "^  [a-z]+:" "$CONFIG_FILE" | sed 's/://' | while read -r agent; do
      local model=$(grep -A 5 "^  ${agent}:" "$CONFIG_FILE" | grep "model:" | head -1 | sed 's/.*model: *"\(.*\)".*/\1/' || echo "default")
      local perm=$(grep -A 5 "^  ${agent}:" "$CONFIG_FILE" | grep "permissionMode:" | head -1 | sed 's/.*permissionMode: *"\(.*\)".*/\1/' || echo "not set")
      echo "  - $agent (model: $model, permissionMode: $perm)"
    done
    echo ""

    # Show workflow
    echo -e "${BLUE}Workflow:${NC}"
    sed -n '/^workflow:/,/^[a-z]/p' "$CONFIG_FILE" | grep '^ *- ' | sed 's/^ */  /'
    echo ""

    # Show max iterations
    local max_iter=$(grep "^maxIterations:" "$CONFIG_FILE" | sed 's/maxIterations: *//' || echo "10")
    echo -e "${BLUE}Max iterations:${NC} $max_iter"
    echo ""

    return 0
  else
    echo -e "${YELLOW}⚠${NC} No configuration found at: $CONFIG_FILE"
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

# Check if agent has a specific field
agent_has_field() {
  local agent="$1"
  local field="$2"

  grep -A 10 "^  ${agent}:" "$CONFIG_FILE" | grep -q "${field}:" 2>/dev/null
}

# Get agent field value
get_agent_field() {
  local agent="$1"
  local field="$2"

  grep -A 10 "^  ${agent}:" "$CONFIG_FILE" | grep "${field}:" | head -1 | sed "s/.*${field}: *\"\(.*\)\".*/\1/"
}

# Add field to agent in config
add_field_to_agent() {
  local agent="$1"
  local field="$2"
  local value="$3"

  # Find the line with "  agent:" and add the field after it
  local temp_file=$(mktemp)
  awk -v agent="  ${agent}:" -v field="    ${field}: \"${value}\"" '
    $0 == agent {
      print
      print field
      next
    }
    { print }
  ' "$CONFIG_FILE" > "$temp_file"
  mv "$temp_file" "$CONFIG_FILE"
}

# Copy agent template files to project folder
copy_agent_templates() {
  local source_dir="${SCRIPT_DIR}/../agents"
  local dest_dir=".claude/orchestrator/agents"

  echo ""
  echo -e "${BLUE}=== Agent Templates ===${NC}"
  echo ""

  mkdir -p "$dest_dir"

  local copied=0
  local skipped=0

  for agent_file in "$source_dir"/*.md; do
    if [[ -f "$agent_file" ]]; then
      local filename=$(basename "$agent_file")
      local dest_file="$dest_dir/$filename"

      if [[ -f "$dest_file" ]]; then
        echo -e "  ${YELLOW}⚠${NC} $filename already exists (keeping existing)"
        ((skipped++))
      else
        cp "$agent_file" "$dest_file"
        echo -e "  ${GREEN}✓${NC} Copied $filename"
        ((copied++))
      fi
    fi
  done

  if [[ $copied -gt 0 ]]; then
    echo ""
    echo "Agent templates copied to: $dest_dir"
  fi

  if [[ $skipped -gt 0 ]]; then
    echo "Existing agent files preserved (${skipped} files)"
  fi
}

# Upgrade existing configuration with new features
upgrade_config() {
  echo "========================================"
  echo -e "${BLUE}Orchestrator Configuration Upgrade${NC}"
  echo "========================================"
  echo ""

  if [[ ! -f "$CONFIG_FILE" ]]; then
    echo -e "${RED}✗${NC} No configuration found at: $CONFIG_FILE"
    echo ""
    echo "Run with --interactive to create a new configuration."
    exit 1
  fi

  # Show current config
  check_config

  echo "========================================"
  echo -e "${BLUE}Checking for upgrades...${NC}"
  echo "========================================"
  echo ""

  local changes_made=false

  # Check each agent for missing permissionMode
  echo -e "${BLUE}Checking permission modes...${NC}"
  for agent in planner dev reviewer; do
    if grep -q "^  ${agent}:" "$CONFIG_FILE"; then
      if ! agent_has_field "$agent" "permissionMode"; then
        echo -e "  ${YELLOW}⚠${NC} Agent '$agent' is missing permissionMode"
        if confirm "    Add permissionMode: \"acceptEdits\" to $agent?"; then
          add_field_to_agent "$agent" "permissionMode" "acceptEdits"
          echo -e "    ${GREEN}✓${NC} Added permissionMode to $agent"
          changes_made=true
        fi
      else
        local perm=$(get_agent_field "$agent" "permissionMode")
        echo -e "  ${GREEN}✓${NC} Agent '$agent' has permissionMode: $perm"
      fi
    fi
  done
  echo ""

  # Check for custom agents without permissionMode
  echo -e "${BLUE}Checking custom agents...${NC}"
  local custom_agents=$(grep -E "^  [a-z]+:" "$CONFIG_FILE" | sed 's/://' | grep -v -E "planner|dev|reviewer" | xargs)
  if [[ -n "$custom_agents" ]]; then
    for agent in $custom_agents; do
      if ! agent_has_field "$agent" "permissionMode"; then
        echo -e "  ${YELLOW}⚠${NC} Custom agent '$agent' is missing permissionMode"
        if confirm "    Add permissionMode: \"acceptEdits\" to $agent?"; then
          add_field_to_agent "$agent" "permissionMode" "acceptEdits"
          echo -e "    ${GREEN}✓${NC} Added permissionMode to $agent"
          changes_made=true
        fi
      else
        local perm=$(get_agent_field "$agent" "permissionMode")
        echo -e "  ${GREEN}✓${NC} Custom agent '$agent' has permissionMode: $perm"
      fi
    done
  else
    echo "  No custom agents found"
  fi
  echo ""

  # Check for missing agents
  echo -e "${BLUE}Checking for missing standard agents...${NC}"
  for agent in planner dev reviewer; do
    if ! grep -q "^  ${agent}:" "$CONFIG_FILE"; then
      echo -e "  ${YELLOW}⚠${NC} Standard agent '$agent' is not configured"
      if confirm "    Add $agent agent with default configuration?"; then
        # This would require more complex YAML manipulation
        echo -e "    ${YELLOW}Note:${NC} Please add $agent manually or re-run --interactive"
      fi
    else
      echo -e "  ${GREEN}✓${NC} Agent '$agent' is configured"
    fi
  done
  echo ""

  # Copy any missing agent templates
  copy_agent_templates

  echo ""
  if [[ "$changes_made" == "true" ]]; then
    echo "========================================"
    echo -e "${GREEN}✓ Configuration upgraded!${NC}"
    echo "========================================"
  else
    echo "========================================"
    echo -e "${GREEN}✓ Configuration is up to date${NC}"
    echo "========================================"
  fi
  echo ""
}

# Interactive configuration wizard (for new setups)
interactive_configure() {
  echo "========================================"
  echo -e "${BLUE}Orchestrator Configuration Wizard${NC}"
  echo "========================================"
  echo ""

  # Check if config already exists
  if [[ -f "$CONFIG_FILE" ]]; then
    echo -e "${YELLOW}⚠${NC} Configuration already exists at: $CONFIG_FILE"
    echo ""
    echo "Options:"
    echo "  1) Upgrade existing config (add missing features, keep customizations)"
    echo "  2) Replace with fresh config (backup existing)"
    echo "  3) Cancel"
    echo ""
    read -p "Choose option [1]: " choice
    choice="${choice:-1}"

    case "$choice" in
      1)
        upgrade_config
        return
        ;;
      2)
        # Backup existing config
        BACKUP="${CONFIG_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
        cp "$CONFIG_FILE" "$BACKUP"
        echo -e "${GREEN}✓${NC} Backed up existing config to: $BACKUP"
        echo ""
        ;;
      *)
        echo "Configuration cancelled."
        exit 0
        ;;
    esac
  fi

  echo "This wizard will help you configure your multi-agent orchestrator."
  echo "Default values are provided for quick setup."
  echo ""

  # Copy agent templates to project folder
  copy_agent_templates

  # Basic settings
  echo ""
  echo -e "${BLUE}=== Basic Settings ===${NC}"
  MAX_ITERATIONS=$(prompt_with_default "Maximum iterations" "10")
  DEFAULT_PERMISSION=$(prompt_with_default "Default permission mode (acceptEdits/dontAsk/bypassPermissions)" "acceptEdits")
  echo ""

  # Agent configuration
  echo -e "${BLUE}=== Agent Configuration ===${NC}"
  echo ""

  # Planner
  echo "--- Planner Agent ---"
  if confirm "Include Planner agent?" "y"; then
    PLANNER_MODEL=$(prompt_with_default "Planner model (opus/sonnet/haiku)" "opus")
    # Convert short names to full model IDs
    case "$PLANNER_MODEL" in
      opus) PLANNER_MODEL="claude-opus-4-5-20251101" ;;
      sonnet) PLANNER_MODEL="claude-sonnet-4-5-20250929" ;;
      haiku) PLANNER_MODEL="claude-haiku-4-0-20250107" ;;
    esac
    PLANNER_SIGNAL=$(prompt_with_default "Planner completion signal" "PLAN_COMPLETE")
    USE_PLANNER=true
  else
    USE_PLANNER=false
  fi
  echo ""

  # Developer
  echo "--- Developer Agent ---"
  if confirm "Include Developer agent?" "y"; then
    DEV_MODEL=$(prompt_with_default "Developer model (opus/sonnet/haiku)" "sonnet")
    case "$DEV_MODEL" in
      opus) DEV_MODEL="claude-opus-4-5-20251101" ;;
      sonnet) DEV_MODEL="claude-sonnet-4-5-20250929" ;;
      haiku) DEV_MODEL="claude-haiku-4-0-20250107" ;;
    esac
    DEV_SIGNAL=$(prompt_with_default "Developer completion signal" "IMPLEMENTATION_COMPLETE")
    USE_DEV=true
  else
    USE_DEV=false
  fi
  echo ""

  # Reviewer
  echo "--- Reviewer Agent ---"
  if confirm "Include Reviewer agent?" "y"; then
    REVIEWER_MODEL=$(prompt_with_default "Reviewer model (opus/sonnet/haiku)" "sonnet")
    case "$REVIEWER_MODEL" in
      opus) REVIEWER_MODEL="claude-opus-4-5-20251101" ;;
      sonnet) REVIEWER_MODEL="claude-sonnet-4-5-20250929" ;;
      haiku) REVIEWER_MODEL="claude-haiku-4-0-20250107" ;;
    esac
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
      AGENT_MODEL=$(prompt_with_default "Agent model (opus/sonnet/haiku)" "sonnet")
      case "$AGENT_MODEL" in
        opus) AGENT_MODEL="claude-opus-4-5-20251101" ;;
        sonnet) AGENT_MODEL="claude-sonnet-4-5-20250929" ;;
        haiku) AGENT_MODEL="claude-haiku-4-0-20250107" ;;
      esac
      AGENT_SIGNAL=$(prompt_with_default "Completion signal" "$(echo ${AGENT_NAME} | tr '[:lower:]' '[:upper:]')_COMPLETE")

      CUSTOM_AGENTS+=("${AGENT_NAME}:${AGENT_ROLE}:${AGENT_MODEL}:${AGENT_SIGNAL}")

      if ! confirm "Add another custom agent?" "n"; then
        break
      fi
    done
  fi
  echo ""

  # Workflow configuration
  echo -e "${BLUE}=== Workflow Configuration ===${NC}"
  echo ""
  echo "Default workflow: planner → dev → reviewer"

  WORKFLOW="planner, dev, reviewer"
  if confirm "Customize workflow order?" "n"; then
    echo "Enter workflow as comma-separated agent names (e.g., 'planner,dev,tester,reviewer')"
    WORKFLOW=$(prompt_with_default "Workflow" "$WORKFLOW")
  fi
  echo ""

  # Generate configuration file
  echo -e "${BLUE}=== Generating Configuration ===${NC}"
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
    permissionMode: "${DEFAULT_PERMISSION}"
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
    permissionMode: "${DEFAULT_PERMISSION}"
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
    permissionMode: "${DEFAULT_PERMISSION}"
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
    permissionMode: "${DEFAULT_PERMISSION}"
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

## Permission Modes

Each agent has a \`permissionMode\` setting:
- \`acceptEdits\` - Auto-approve file edits (recommended)
- \`dontAsk\` - Approve safe operations, deny risky ones
- \`bypassPermissions\` - Skip all checks (sandboxed environments only)

## Customization

Edit this file to:
- Add new agents
- Change workflow order
- Adjust max iterations
- Configure models and signals

## See Also

- /orchestrator:orchestrate - Start orchestration
- /orchestrator:status - Check status
EOF

  echo -e "${GREEN}✓${NC} Configuration saved to: $CONFIG_FILE"
  echo ""
  echo "========================================"
  echo -e "${GREEN}Setup Complete${NC}"
  echo "========================================"
  echo ""
  echo "Files created:"
  echo -e "  ${GREEN}✓${NC} Configuration: $CONFIG_FILE"
  echo -e "  ${GREEN}✓${NC} Agent templates: $AGENTS_DIR/"
  echo ""
  echo "To customize agent behavior for this project:"
  echo "  Edit files in $AGENTS_DIR/"
  echo ""
  echo "To start orchestration:"
  echo "  /orchestrator:orchestrate \"Your task description\""
  echo ""
  echo "To upgrade config later (add new features):"
  echo "  /orchestrator:configure (choose option 1)"
}

# Main script logic
case "${1:-}" in
  --check)
    check_config
    ;;
  --interactive)
    interactive_configure
    ;;
  --upgrade)
    upgrade_config
    ;;
  *)
    echo "Usage: configure-agents.sh [--check|--interactive|--upgrade]"
    echo ""
    echo "Options:"
    echo "  --check        Check current configuration status"
    echo "  --interactive  Run interactive configuration wizard"
    echo "  --upgrade      Upgrade existing config with new features"
    exit 1
    ;;
esac
