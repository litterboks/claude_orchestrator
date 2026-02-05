#!/usr/bin/env bash
#
# run-agent.sh - Helper script to run a single agent
#
# Usage: run-agent.sh <agent-name> <prompt> [context-files...]
#

set -euo pipefail

# Script directory and artifacts location
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(dirname "$SCRIPT_DIR")}"
CURRENT_PLAN_FILE=".claude/orchestrator/current-plan"

# Determine artifacts directory - use current plan if available
if [[ -z "${ARTIFACTS_DIR:-}" ]]; then
  CURRENT_PLAN=$(cat "$CURRENT_PLAN_FILE" 2>/dev/null || echo "")
  if [[ -n "$CURRENT_PLAN" ]]; then
    ARTIFACTS_DIR=".claude/orchestrator/artifacts/$CURRENT_PLAN"
  else
    ARTIFACTS_DIR=".claude/orchestrator/artifacts"
  fi
fi

# Agent name and prompt
AGENT_NAME="${1:-}"
PROMPT="${2:-}"
shift 2 || true
CONTEXT_FILES=("$@")

if [[ -z "$AGENT_NAME" ]] || [[ -z "$PROMPT" ]]; then
  echo "Usage: run-agent.sh <agent-name> <prompt> [context-files...]"
  exit 1
fi

# Load agent configuration from .claude/orchestrator.local.md
CONFIG_FILE=".claude/orchestrator.local.md"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Error: Configuration file not found: $CONFIG_FILE"
  echo "Run /orchestrator:configure to create it"
  exit 1
fi

# Extract YAML frontmatter and parse agent configuration
# This is a simplified parser - assumes valid YAML structure
AGENT_ROLE=$(grep -A 10 "^  ${AGENT_NAME}:" "$CONFIG_FILE" | grep "role:" | head -1 | sed 's/.*role: *"\(.*\)".*/\1/')
AGENT_MODEL=$(grep -A 10 "^  ${AGENT_NAME}:" "$CONFIG_FILE" | grep "model:" | head -1 | sed 's/.*model: *"\(.*\)".*/\1/')
COMPLETION_SIGNAL=$(grep -A 10 "^  ${AGENT_NAME}:" "$CONFIG_FILE" | grep "completionSignal:" | head -1 | sed 's/.*completionSignal: *"\(.*\)".*/\1/')

# Load agent prompt from local agent file (if exists) or fall back to config
LOCAL_AGENT_FILE=".claude/orchestrator/agents/${AGENT_NAME}.md"
if [[ -f "$LOCAL_AGENT_FILE" ]]; then
  # Read agent prompt from local file (skip YAML frontmatter between --- markers)
  AGENT_PROMPT=$(sed -n '/^---$/,/^---$/d; p' "$LOCAL_AGENT_FILE")
  echo "Using local agent file: $LOCAL_AGENT_FILE"
else
  # Fall back to inline systemPrompt from config
  AGENT_PROMPT=$(grep -A 20 "^  ${AGENT_NAME}:" "$CONFIG_FILE" | sed -n '/systemPrompt:/,/^    [a-z]/p' | sed '1d;$d' | sed 's/^      //')
  echo "Using inline config prompt"
fi

if [[ -z "$AGENT_ROLE" ]]; then
  echo "Error: Agent '${AGENT_NAME}' not found in configuration"
  exit 1
fi

echo "========================================"
echo "🤖 Running ${AGENT_ROLE} Agent"
echo "========================================"
echo ""

# Build context from artifact files
CONTEXT_CONTENT=""
for file in "${CONTEXT_FILES[@]}"; do
  filepath="${ARTIFACTS_DIR}/${file}"
  if [[ -f "$filepath" ]]; then
    CONTEXT_CONTENT="${CONTEXT_CONTENT}

=== Content from ${file} ===
$(cat "$filepath")
"
  fi
done

# Build full prompt with system prompt, context, and task
FULL_PROMPT="${AGENT_PROMPT}

${CONTEXT_CONTENT}

=== Your Task ===
${PROMPT}"

# Create temporary prompt file
PROMPT_FILE="${ARTIFACTS_DIR}/.${AGENT_NAME}_prompt.txt"
mkdir -p "$ARTIFACTS_DIR"
echo "$FULL_PROMPT" > "$PROMPT_FILE"

# Convert full model name to short form for Claude CLI
# e.g., "claude-opus-4-5-20251101" -> "opus"
MODEL_FLAG=""
if [[ -n "$AGENT_MODEL" ]]; then
  if [[ "$AGENT_MODEL" == *"opus"* ]]; then
    MODEL_FLAG="--model opus"
  elif [[ "$AGENT_MODEL" == *"haiku"* ]]; then
    MODEL_FLAG="--model haiku"
  elif [[ "$AGENT_MODEL" == *"sonnet"* ]]; then
    MODEL_FLAG="--model sonnet"
  fi
  echo "Using model: ${AGENT_MODEL} (${MODEL_FLAG})"
fi

# Call Claude CLI with the prompt
# Using -p flag to read from file, interactive mode for real-time output
echo "Calling Claude CLI..."
echo ""

# Permission mode configuration
# Options: default, dontAsk, acceptEdits, bypassPermissions, plan
PERMISSION_MODE=$(grep -A 10 "^  ${AGENT_NAME}:" "$CONFIG_FILE" | grep "permissionMode:" | head -1 | sed 's/.*permissionMode: *"\(.*\)".*/\1/')
PERMISSION_MODE="${PERMISSION_MODE:-acceptEdits}"  # Default to acceptEdits - agents should use native tools, not Bash for file ops

PERMISSION_FLAG=""
if [[ -n "$PERMISSION_MODE" ]]; then
  PERMISSION_FLAG="--permission-mode $PERMISSION_MODE"
  echo "Permission mode: $PERMISSION_MODE"
fi

# Allowed tools configuration (optional)
ALLOWED_TOOLS=$(grep -A 10 "^  ${AGENT_NAME}:" "$CONFIG_FILE" | grep "allowedTools:" | head -1 | sed 's/.*allowedTools: *"\(.*\)".*/\1/')
ALLOWED_TOOLS_FLAG=""
if [[ -n "$ALLOWED_TOOLS" ]]; then
  ALLOWED_TOOLS_FLAG="--allowedTools $ALLOWED_TOOLS"
  echo "Allowed tools: $ALLOWED_TOOLS"
fi

OUTPUT=""
if command -v claude &> /dev/null; then
  # Build full command with permission flags
  CLAUDE_CMD="claude $MODEL_FLAG $PERMISSION_FLAG $ALLOWED_TOOLS_FLAG -p \"$PROMPT_FILE\""
  echo "Command: $CLAUDE_CMD"

  # Interactive mode - stream output to user
  if [[ -t 1 ]]; then
    # Terminal output - show real-time
    OUTPUT=$(eval "$CLAUDE_CMD" 2>&1 | tee /dev/tty)
  else
    # Non-terminal - just capture
    OUTPUT=$(eval "$CLAUDE_CMD" 2>&1)
  fi
else
  echo "Error: Claude CLI not found. Please install Claude Code."
  exit 1
fi

echo ""
echo "========================================"
echo "✓ ${AGENT_ROLE} completed"
echo "========================================"
echo ""

# Save agent output to result file
RESULT_FILE="${ARTIFACTS_DIR}/.${AGENT_NAME}_result.txt"
echo "$OUTPUT" > "$RESULT_FILE"

# Check for pause signal (user input needed) first
PAUSE_SIGNAL="NEED_USER_INPUT"
if echo "$OUTPUT" | grep -q "<signal>${PAUSE_SIGNAL}</signal>"; then
  echo "⏸ Agent paused - needs user input"

  # Extract question block
  QUESTION=$(echo "$OUTPUT" | sed -n '/<question>/,/<\/question>/p')
  echo "$QUESTION" > "${ARTIFACTS_DIR}/.${AGENT_NAME}_question.txt"
  echo "paused" > "${ARTIFACTS_DIR}/.${AGENT_NAME}_completed"

# Check for completion signal
elif echo "$OUTPUT" | grep -q "<signal>${COMPLETION_SIGNAL}</signal>"; then
  echo "✓ Completion signal detected: ${COMPLETION_SIGNAL}"
  echo "true" > "${ARTIFACTS_DIR}/.${AGENT_NAME}_completed"
else
  echo "⚠ No completion signal detected"
  echo "false" > "${ARTIFACTS_DIR}/.${AGENT_NAME}_completed"
fi

# Output result file path for caller to read
echo "$RESULT_FILE"
