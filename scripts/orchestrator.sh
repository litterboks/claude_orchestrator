#!/usr/bin/env bash
#
# orchestrator.sh - Multi-agent orchestration for Claude Code
#
# Usage: orchestrator.sh "task description"
#

set -euo pipefail

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(dirname "$SCRIPT_DIR")}"
CONFIG_FILE=".claude/orchestrator.local.md"
ARTIFACTS_BASE=".claude/orchestrator/artifacts"
CURRENT_PLAN_FILE=".claude/orchestrator/current-plan"
MAX_ITERATIONS=10
PLAN_NAME=""
PLAN_ID=""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Initialize
init() {
  echo -e "${BLUE}🚀 Multi-Agent Orchestrator${NC}\n"

  # Check if configuration exists
  if [[ ! -f "$CONFIG_FILE" ]]; then
    echo -e "${RED}✗ Configuration not found: $CONFIG_FILE${NC}"
    echo ""
    echo "Please run: /orchestrator:configure"
    echo ""
    exit 1
  fi

  # Load max iterations from config
  if grep -q "^maxIterations:" "$CONFIG_FILE"; then
    MAX_ITERATIONS=$(grep "^maxIterations:" "$CONFIG_FILE" | sed 's/maxIterations: *//')
  fi

  # Generate unique plan ID with optional name prefix
  local timestamp=$(date +"%Y%m%d-%H%M%S")
  if [[ -n "$PLAN_NAME" ]]; then
    # Sanitize name: lowercase, replace spaces/special chars with dashes
    local safe_name=$(echo "$PLAN_NAME" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//' | sed 's/-$//')
    PLAN_ID="${safe_name}-${timestamp}"
  else
    PLAN_ID="$timestamp"
  fi

  # Set artifacts directory with plan ID
  ARTIFACTS_DIR="${ARTIFACTS_BASE}/${PLAN_ID}"

  # Create artifacts directory
  mkdir -p "$ARTIFACTS_DIR/implementation"

  # Save current plan ID for other scripts to reference
  mkdir -p "$(dirname "$CURRENT_PLAN_FILE")"
  echo "$PLAN_ID" > "$CURRENT_PLAN_FILE"

  echo -e "${GREEN}✓${NC} Configuration loaded: $CONFIG_FILE"
  echo -e "${GREEN}✓${NC} Plan ID: $PLAN_ID"
  echo -e "${GREEN}✓${NC} Artifacts directory: $ARTIFACTS_DIR"
  echo -e "${GREEN}✓${NC} Max iterations: $MAX_ITERATIONS"
}

# Extract workflow from config
get_workflow() {
  # Extract workflow section from YAML frontmatter only (between --- markers)
  # Stop at next top-level key (no indentation) or closing ---
  sed -n '/^---$/,/^---$/p' "$CONFIG_FILE" | \
    sed -n '/^workflow:/,/^[a-z]/p' | \
    grep '^ *- ' | \
    sed 's/^ *- *//' | \
    grep -v '^$' | \
    head -20
}

# Get agent configuration field
get_agent_field() {
  local agent_name=$1
  local field=$2

  # Extract field from YAML frontmatter only
  local frontmatter=$(sed -n '/^---$/,/^---$/p' "$CONFIG_FILE")

  if [[ "$field" == "systemPrompt" ]]; then
    # Multi-line field - extract until next field or agent
    echo "$frontmatter" | \
      sed -n "/^  ${agent_name}:/,/^  [a-z]/p" | \
      sed -n '/systemPrompt:/,/^    [a-z]/p' | \
      sed '1d;$d' | \
      sed 's/^      //'
  else
    # Single-line field
    echo "$frontmatter" | \
      grep -A 10 "^  ${agent_name}:" | \
      grep "${field}:" | \
      head -1 | \
      sed "s/.*${field}: *\"\(.*\)\".*/\1/"
  fi
}

# Update status artifact
update_status() {
  local iteration=$1
  local agent=$2
  local phase=$3
  local summary=$4

  local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

  # Read existing events if status exists
  local events="[]"
  if [[ -f "$ARTIFACTS_DIR/status.json" ]]; then
    events=$(grep -o '"events": *\[.*\]' "$ARTIFACTS_DIR/status.json" || echo '[]')
    events=${events#'"events": '}
  fi

  # Create status JSON
  cat > "$ARTIFACTS_DIR/status.json" << EOF
{
  "running": true,
  "iteration": ${iteration},
  "maxIterations": ${MAX_ITERATIONS},
  "currentAgent": "${agent}",
  "phase": "${phase}",
  "summary": "${summary}",
  "events": ${events}
}
EOF
}

# Add event to status
add_status_event() {
  local agent=$1
  local event=$2

  if [[ ! -f "$ARTIFACTS_DIR/status.json" ]]; then
    return
  fi

  local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

  # Simple event appending (not perfect JSON manipulation but works)
  local temp_file=$(mktemp)
  sed 's/"events": *\[/"events": [{"timestamp":"'"$timestamp"'","agent":"'"$agent"'","event":"'"$event"'"},/' \
    "$ARTIFACTS_DIR/status.json" > "$temp_file"
  mv "$temp_file" "$ARTIFACTS_DIR/status.json"
}

# Run a single agent using the helper script
run_agent() {
  local agent_name=$1
  local prompt=$2
  shift 2
  local context_files=("$@")

  local role=$(get_agent_field "$agent_name" "role")

  echo ""
  echo "============================================================"
  echo -e "${BLUE}🤖 Running ${role} Agent${NC}"
  echo "============================================================"
  echo ""

  # Update status
  update_status "$current_iteration" "$agent_name" "$(echo $role)" "$prompt"

  # Build context file arguments
  local context_args=()
  for file in "${context_files[@]}"; do
    if [[ -f "$ARTIFACTS_DIR/$file" ]]; then
      context_args+=("$file")
    fi
  done

  # Use the run-agent.sh helper
  local result_file
  if result_file=$("$SCRIPT_DIR/run-agent.sh" "$agent_name" "$prompt" "${context_args[@]}" 2>&1); then
    local output=$(cat "$result_file" 2>/dev/null || echo "")

    # Show output to user (verbose)
    echo ""
    echo -e "${GREEN}${role} Output:${NC}"
    echo ""
    echo "$output"
    echo ""

    # Add event to status
    add_status_event "$agent_name" "Completed execution"

    return 0
  else
    echo -e "${RED}✗ Agent failed: ${agent_name}${NC}"
    add_status_event "$agent_name" "Failed with error"
    return 1
  fi
}

# Prompt user with multiple choice question
prompt_user_question() {
  local agent_name=$1
  local question_file="$ARTIFACTS_DIR/.${agent_name}_question.txt"

  if [[ ! -f "$question_file" ]]; then
    echo "Error: Question file not found"
    return 1
  fi

  echo ""
  echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo -e "${YELLOW}Agent needs your input${NC}"
  echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo ""

  # Extract and display prompt
  local prompt=$(sed -n 's/.*<prompt>\(.*\)<\/prompt>.*/\1/p' "$question_file")
  if [[ -z "$prompt" ]]; then
    # Try multiline extraction
    prompt=$(sed -n '/<prompt>/,/<\/prompt>/p' "$question_file" | sed '1s/<prompt>//;$s/<\/prompt>//' | tr '\n' ' ')
  fi
  echo -e "${BLUE}$prompt${NC}"
  echo ""

  # Extract and display options
  local options=()
  local i=1
  while IFS= read -r line; do
    if echo "$line" | grep -q '<option'; then
      local value=$(echo "$line" | sed 's/.*value="\([^"]*\)".*/\1/')
      local label=$(echo "$line" | sed 's/.*>\(.*\)<\/option>.*/\1/')
      options+=("$value")
      echo "  $i) $label"
      ((i++))
    fi
  done < "$question_file"

  echo ""
  echo "  0) Other (provide custom answer)"
  echo ""

  # Get user input
  local choice
  read -p "Your choice: " choice

  # Process choice
  local response=""
  if [[ "$choice" == "0" ]]; then
    read -p "Enter your custom answer: " response
  elif [[ "$choice" =~ ^[0-9]+$ ]] && [[ $choice -ge 1 ]] && [[ $choice -le ${#options[@]} ]]; then
    response="${options[$((choice-1))]}"
    echo "Selected: $response"
  else
    # Treat as custom text input
    response="$choice"
  fi

  # Save response
  echo "$response" > "$ARTIFACTS_DIR/.${agent_name}_user_response.txt"
  add_status_event "$agent_name" "User responded: $response"

  echo ""
  echo -e "${GREEN}✓ Response saved${NC}"
  echo ""
}

# Extract JSON from text (handles markdown code blocks)
extract_json() {
  local text=$1

  # Try to extract JSON from markdown code blocks
  if echo "$text" | grep -q '```json'; then
    echo "$text" | sed -n '/```json/,/```/p' | sed '1d;$d'
  elif echo "$text" | grep -q '```'; then
    echo "$text" | sed -n '/```/,/```/p' | sed '1d;$d'
  else
    # Try to extract any JSON object
    echo "$text" | grep -o '{[^}]*}' | head -1
  fi
}

# Save artifact
save_artifact() {
  local filename=$1
  local content=$2

  mkdir -p "$(dirname "$ARTIFACTS_DIR/$filename")"
  echo "$content" > "$ARTIFACTS_DIR/$filename"
  echo -e "${GREEN}✓${NC} Saved artifact: $filename"
}

# Main orchestration loop
orchestrate() {
  local task=$1

  echo -e "\n${BLUE}📋 Task:${NC} $task\n"

  # Get workflow from configuration
  local workflow_agents=()
  while IFS= read -r agent; do
    workflow_agents+=("$agent")
  done < <(get_workflow)

  if [[ ${#workflow_agents[@]} -eq 0 ]]; then
    echo -e "${RED}✗ No workflow defined in configuration${NC}"
    exit 1
  fi

  echo -e "${BLUE}Workflow:${NC} ${workflow_agents[*]}"
  echo ""

  local review_approved=false
  current_iteration=0

  while [[ "$review_approved" == "false" ]] && [[ $current_iteration -lt $MAX_ITERATIONS ]]; do
    ((current_iteration++))
    echo -e "\n${YELLOW}🔄 Iteration $current_iteration/$MAX_ITERATIONS${NC}\n"

    # Execute workflow
    for agent_name in "${workflow_agents[@]}"; do
      # Check if this is planner and not first iteration - skip
      if [[ "$agent_name" == "planner" ]] && [[ $current_iteration -gt 1 ]]; then
        echo "Skipping planner (only runs on first iteration)"
        continue
      fi

      # Determine agent-specific prompt
      local agent_prompt=""
      local context_files=()

      case "$agent_name" in
        planner)
          agent_prompt="$task"
          ;;
        dev)
          if [[ $current_iteration -eq 1 ]]; then
            agent_prompt="Implement the solution according to the plan"
          else
            agent_prompt="Fix the issues identified in the review and re-implement"
          fi
          context_files=("plan.json" "review.json")
          ;;
        reviewer)
          agent_prompt="Review the implementation against the plan"
          context_files=("plan.json" "implementation/dev_output.txt")
          ;;
        *)
          # Generic custom agent
          agent_prompt="Complete your assigned task"
          context_files=("plan.json" "review.json" "implementation/dev_output.txt")
          ;;
      esac

      # Run the agent (with loop for handling pause/resume)
      local max_questions=5
      local question_count=0
      while true; do
        if ! run_agent "$agent_name" "$agent_prompt" "${context_files[@]}"; then
          echo -e "${RED}✗ Agent execution failed${NC}"
          exit 1
        fi

        # Check if agent paused for user input
        local agent_status=$(cat "$ARTIFACTS_DIR/.${agent_name}_completed" 2>/dev/null || echo "false")
        if [[ "$agent_status" == "paused" ]]; then
          ((question_count++))
          if [[ $question_count -gt $max_questions ]]; then
            echo -e "${RED}✗ Too many questions from agent (max $max_questions)${NC}"
            exit 1
          fi

          # Prompt user and get response
          prompt_user_question "$agent_name"

          # Update prompt to include user response and re-run
          agent_prompt="Continue with the user's response. User answered: $(cat "$ARTIFACTS_DIR/.${agent_name}_user_response.txt")"
          context_files+=(".${agent_name}_user_response.txt")

          echo -e "${BLUE}Resuming agent with user response...${NC}"
          continue
        fi

        # Agent completed (not paused), exit loop
        break
      done

      # Process agent output based on type
      local agent_result="$ARTIFACTS_DIR/.${agent_name}_result.txt"

      if [[ "$agent_name" == "planner" ]]; then
        # Save plan
        local planner_output=$(cat "$agent_result")
        local plan_json=$(extract_json "$planner_output")

        if [[ -n "$plan_json" ]] && [[ "$plan_json" != "{}" ]]; then
          save_artifact "plan.json" "$plan_json"
        else
          save_artifact "plan.txt" "$planner_output"
        fi

      elif [[ "$agent_name" == "dev" ]]; then
        # Save implementation
        local dev_output=$(cat "$agent_result")
        save_artifact "implementation/dev_output.txt" "$dev_output"

      elif [[ "$agent_name" == "reviewer" ]]; then
        # Process review
        local reviewer_output=$(cat "$agent_result")
        local review_json=$(extract_json "$reviewer_output")

        if [[ -n "$review_json" ]] && [[ "$review_json" != "{}" ]]; then
          save_artifact "review.json" "$review_json"

          # Check if approved (must have approved: true AND completion signal)
          local has_approved=$(echo "$review_json" | grep -o '"approved": *true' || echo "")
          local has_signal=$(cat "$ARTIFACTS_DIR/.${agent_name}_completed" 2>/dev/null || echo "false")

          if [[ -n "$has_approved" ]] && [[ "$has_signal" == "true" ]]; then
            review_approved=true
            echo -e "\n${GREEN}✅ Review approved! Implementation complete.${NC}\n"
            add_status_event "reviewer" "Review approved - task complete"
          else
            echo -e "\n${YELLOW}❌ Review rejected. Will retry in next iteration.${NC}\n"
            add_status_event "reviewer" "Review rejected - needs fixes"

            # Show issues if available
            if echo "$review_json" | grep -q '"issues"'; then
              echo -e "${YELLOW}Issues found:${NC}"
              echo "$review_json" | grep -A 3 '"issues"'
              echo ""
            fi
          fi
        else
          save_artifact "review.txt" "$reviewer_output"

          # Check for signal even without JSON
          local has_signal=$(cat "$ARTIFACTS_DIR/.${agent_name}_completed" 2>/dev/null || echo "false")
          if [[ "$has_signal" == "true" ]]; then
            review_approved=true
            echo -e "\n${GREEN}✅ Review approved! Implementation complete.${NC}\n"
          fi
        fi
      fi
    done

    # Break if approved
    if [[ "$review_approved" == "true" ]]; then
      break
    fi
  done

  # Final status
  if [[ "$review_approved" == "false" ]]; then
    echo -e "\n${YELLOW}⚠️  Max iterations ($MAX_ITERATIONS) reached without approval.${NC}\n"
    add_status_event "orchestrator" "Max iterations reached without approval"
  fi

  # Mark orchestration complete
  cat > "$ARTIFACTS_DIR/status.json" << EOF
{
  "running": false,
  "completed": true,
  "approved": $(if [[ "$review_approved" == "true" ]]; then echo "true"; else echo "false"; fi),
  "iterations": ${current_iteration},
  "maxIterations": ${MAX_ITERATIONS}
}
EOF

  echo -e "\n${GREEN}📁 All artifacts saved to:${NC} $ARTIFACTS_DIR\n"
  echo -e "${GREEN}✓ Orchestration complete${NC}\n"

  # Summary
  echo "=================================="
  echo "Orchestration Summary"
  echo "=================================="
  echo "Plan ID: $PLAN_ID"
  echo "Task: $task"
  echo "Iterations: $current_iteration / $MAX_ITERATIONS"
  echo "Status: $(if [[ "$review_approved" == "true" ]]; then echo "Approved ✓"; else echo "Max iterations reached"; fi)"
  echo ""
  echo "Artifacts:"
  if [[ -f "$ARTIFACTS_DIR/plan.json" ]]; then
    echo "  ✓ Plan: $ARTIFACTS_DIR/plan.json"
  fi
  if [[ -f "$ARTIFACTS_DIR/implementation/dev_output.txt" ]]; then
    echo "  ✓ Implementation: $ARTIFACTS_DIR/implementation/"
  fi
  if [[ -f "$ARTIFACTS_DIR/review.json" ]]; then
    echo "  ✓ Review: $ARTIFACTS_DIR/review.json"
  fi
  echo ""
  echo "All plans: ls $ARTIFACTS_BASE/"
  echo ""
}

# Main
main() {
  # Parse --name flag
  while [[ $# -gt 0 ]]; do
    case $1 in
      --name)
        PLAN_NAME="$2"
        shift 2
        ;;
      *)
        break
        ;;
    esac
  done

  local task="${*:-}"

  if [[ -z "$task" ]]; then
    echo "Usage: orchestrator.sh [--name PLAN_NAME] \"task description\""
    echo ""
    echo "Options:"
    echo "  --name NAME   Optional name prefix for the plan (e.g., 'auth-feature')"
    exit 1
  fi

  init
  orchestrate "$task"
}

main "$@"
