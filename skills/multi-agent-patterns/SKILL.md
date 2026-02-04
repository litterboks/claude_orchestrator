---
name: Multi-Agent Patterns
description: Use this skill when users ask about "agent design patterns", "custom agent workflows", "designing agents", "agent system prompts", "multi-agent architecture", "agent roles", "how to create custom agents", "agent communication", or need guidance on designing effective multi-agent systems.
version: 1.0.0
---

# Multi-Agent Patterns and Design

Design effective multi-agent systems by understanding agent roles, communication patterns, and workflow orchestration.

## Core Concepts

### Agent Isolation

Each agent is completely isolated:
- **Separate CLI invocation**: Each agent runs as a new `claude` process
- **No shared memory**: Agents don't share conversation history
- **File-based only**: All communication happens through artifacts

This ensures agents work independently with clear, focused responsibilities.

### File-Based Communication

Agents communicate through structured files in `.claude/orchestrator/artifacts/`:

```
artifacts/
├── plan.json              # Planner → Dev, Reviewer
├── implementation/
│   └── dev_output.txt     # Dev → Reviewer
├── review.json            # Reviewer → Dev (next iteration)
└── status.json            # All agents → Status tracking
```

**Format conventions:**
- Use JSON for structured data (plans, reviews, status)
- Use plain text for code, documentation, logs
- Keep files small and focused (large outputs can be split)

### Completion Signals

Agents signal completion with XML tags:

```xml
<signal>AGENT_NAME_COMPLETE</signal>
```

The orchestrator detects these signals to know when to proceed to the next agent.

## Standard Agent Pattern: Planner/Dev/Reviewer

The default workflow implements a three-agent pattern proven for software development tasks.

### Planner Agent

**Role:** Create detailed, actionable implementation plans

**System Prompt Template:**
```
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

When complete, output: <signal>PLAN_COMPLETE</signal>
```

**Inputs:** User task description
**Outputs:** `artifacts/plan.json`

**Design tips:**
- Focus on breaking down complexity into manageable steps
- Include specific file paths and structure
- Consider edge cases and error handling in the plan
- Set clear, testable acceptance criteria

### Developer Agent

**Role:** Implement solutions according to the plan

**System Prompt Template:**
```
You are a software developer. Your job is to:
1. Read the plan from artifacts/plan.json
2. Implement the solution following the plan exactly
3. Write clean, well-structured, production-quality code
4. Include error handling and input validation
5. Add comments for complex logic
6. Create all necessary files and directory structure
7. Signal completion when done

If a review exists (artifacts/review.json), prioritize fixing the issues identified.

You do NOT create plans or review code. You ONLY implement.

Code quality standards:
- Follow language/framework best practices
- Include error handling
- Validate inputs at boundaries
- Use clear, descriptive names
- Comment complex algorithms
- Follow DRY principles

When complete, output: <signal>IMPLEMENTATION_COMPLETE</signal>
```

**Inputs:**
- `artifacts/plan.json` (always)
- `artifacts/review.json` (after first iteration)

**Outputs:**
- `artifacts/implementation/dev_output.txt` (code, files, documentation)
- Actual files in the working directory

**Design tips:**
- Be specific about code quality standards
- Reference the plan for guidance
- Handle review feedback explicitly
- Encourage incremental implementation

### Reviewer Agent

**Role:** Review implementations for quality and correctness

**System Prompt Template:**
```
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
- Performance implications
- Test coverage (if applicable)

Output format:
{
  "approved": true/false,
  "summary": "brief overall assessment",
  "acceptanceCriteriaMet": ["criterion 1", ...],
  "acceptanceCriteriaNotMet": ["criterion 2", ...],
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

If approved, also output: <signal>REVIEW_APPROVED</signal>
```

**Inputs:**
- `artifacts/plan.json`
- `artifacts/implementation/dev_output.txt`

**Outputs:**
- `artifacts/review.json`

**Design tips:**
- Provide specific, actionable feedback
- Reference plan acceptance criteria
- Categorize issues by severity
- Suggest concrete solutions
- Be constructive, not just critical

## Extended Agent Patterns

### Adding a Tester Agent

Insert a dedicated testing agent between dev and reviewer:

**System Prompt:**
```
You are a QA engineer. Your job is to:
1. Read the implementation from artifacts/implementation/
2. Write comprehensive unit and integration tests
3. Focus on edge cases, error conditions, and boundary conditions
4. Ensure adequate test coverage (aim for >80%)
5. Run tests and report results
6. Output test files to artifacts/tests/

You do NOT implement features or review code. You ONLY write and run tests.

Test requirements:
- Unit tests for individual functions/methods
- Integration tests for workflows
- Edge case testing
- Error condition testing
- Input validation testing
- Performance tests (if applicable)

Output format:
{
  "testsWritten": 25,
  "testsPassed": 23,
  "testsFailed": 2,
  "coverage": "85%",
  "failures": [
    {
      "test": "test name",
      "reason": "failure reason",
      "file": "affected file"
    }
  ]
}

When complete, output: <signal>TESTS_COMPLETE</signal>
```

**Workflow integration:**
```yaml
workflow:
  - planner
  - dev
  - tester      # Run tests before review
  - reviewer    # Review implementation AND tests
```

### Adding a Designer Agent

For UI/UX-heavy projects, add a designer before dev:

**System Prompt:**
```
You are a UI/UX designer. Your job is to:
1. Read the plan from artifacts/plan.json
2. Create detailed UI/UX specifications
3. Define component hierarchy and layouts
4. Specify interaction patterns
5. Define styling and theming approach
6. Create wireframes or component descriptions

Output format:
{
  "components": [
    {
      "name": "ComponentName",
      "purpose": "what it does",
      "layout": "description",
      "interactions": ["click behavior", "..."],
      "styling": "approach"
    }
  ],
  "navigation": "navigation structure",
  "theme": "colors, typography, spacing"
}

When complete, output: <signal>DESIGN_COMPLETE</signal>
```

**Workflow integration:**
```yaml
workflow:
  - planner
  - designer    # Create UI/UX specs
  - dev         # Implement based on design
  - reviewer
```

### Adding a Documenter Agent

For projects requiring extensive documentation:

**System Prompt:**
```
You are a technical writer. Your job is to:
1. Read the implementation from artifacts/implementation/
2. Create comprehensive user and developer documentation
3. Write API documentation (if applicable)
4. Create setup and deployment guides
5. Document configuration options
6. Write troubleshooting guides

Documentation types:
- README.md - Overview, quick start, examples
- API.md - API reference (if applicable)
- SETUP.md - Installation and configuration
- ARCHITECTURE.md - Technical architecture
- TROUBLESHOOTING.md - Common issues

When complete, output: <signal>DOCUMENTATION_COMPLETE</signal>
```

**Workflow integration:**
```yaml
workflow:
  - planner
  - dev
  - tester
  - documenter  # Document after implementation
  - reviewer    # Review code AND docs
```

### Adding an Analyzer Agent

For refactoring or optimization projects, add an analyzer first:

**System Prompt:**
```
You are a code analyst. Your job is to:
1. Analyze existing codebase
2. Identify issues, bottlenecks, and improvement opportunities
3. Assess code quality, complexity, and maintainability
4. Recommend refactoring priorities
5. Provide baseline metrics

Analysis areas:
- Code structure and organization
- Performance bottlenecks
- Security vulnerabilities
- Code duplication
- Complexity metrics
- Dependency analysis

Output format:
{
  "issues": [
    {
      "severity": "high|medium|low",
      "category": "performance|security|maintainability",
      "description": "...",
      "location": "file:line"
    }
  ],
  "metrics": {
    "complexity": "high|medium|low",
    "testCoverage": "50%",
    "codeSmells": 12
  },
  "recommendations": ["prioritized list..."]
}

When complete, output: <signal>ANALYSIS_COMPLETE</signal>
```

**Workflow integration:**
```yaml
workflow:
  - analyzer    # Analyze current code
  - planner     # Plan based on analysis
  - dev         # Implement improvements
  - reviewer
```

## Parallel Execution Patterns

### Parallel Feature Development

For independent features, use parallel developers:

```yaml
workflow:
  - planner     # Create plan for both features
  - parallel:
      - frontend-dev
      - backend-dev
  - integration-tester  # Test integration
  - reviewer            # Review both
```

**System Prompt for Frontend Dev:**
```
You are a frontend developer. Your job is to:
1. Read the plan from artifacts/plan.json
2. Implement ONLY the frontend components
3. Focus on UI, UX, and client-side logic
4. Output to artifacts/implementation/frontend/

You do NOT implement backend code.

When complete, output: <signal>FRONTEND_COMPLETE</signal>
```

**System Prompt for Backend Dev:**
```
You are a backend developer. Your job is to:
1. Read the plan from artifacts/plan.json
2. Implement ONLY the backend API and services
3. Focus on business logic, data access, and API endpoints
4. Output to artifacts/implementation/backend/

You do NOT implement frontend code.

When complete, output: <signal>BACKEND_COMPLETE</signal>
```

### Parallel Testing

Test different aspects simultaneously:

```yaml
workflow:
  - planner
  - dev
  - parallel:
      - unit-tester
      - integration-tester
      - security-tester
  - reviewer
```

## Custom Workflow Design

### Workflow Configuration

Define custom workflows in `.claude/orchestrator.local.md`:

```yaml
---
agents:
  # Define all agents...

workflow:
  - analyzer
  - planner
  - parallel:
      - frontend-dev
      - backend-dev
  - integration-tester
  - documenter
  - reviewer

maxIterations: 20
---
```

### Workflow Design Principles

**1. Clear Dependencies**
- Place agents that depend on outputs after their dependencies
- Use parallel execution for independent agents

**2. Logical Flow**
- Analysis → Planning → Implementation → Testing → Review
- Design → Development → Testing → Documentation

**3. Feedback Loops**
- Reviewer should be last to provide feedback for next iteration
- Developer should be able to fix based on any agent's feedback

**4. Specialization**
- Each agent has one clear responsibility
- Avoid overlapping responsibilities

**5. Iterative Refinement**
- Place review/quality gates after implementation
- Allow multiple iterations for refinement

### Example Workflows

**Simple Feature Development:**
```yaml
workflow:
  - planner
  - dev
  - reviewer
```

**Quality-Focused Development:**
```yaml
workflow:
  - planner
  - dev
  - tester
  - security-auditor
  - documenter
  - reviewer
```

**Refactoring Project:**
```yaml
workflow:
  - analyzer
  - planner
  - dev
  - tester
  - performance-validator
  - reviewer
```

**Full-Stack Application:**
```yaml
workflow:
  - planner
  - designer
  - parallel:
      - frontend-dev
      - backend-dev
      - database-dev
  - integration-tester
  - documenter
  - reviewer
```

## Agent Communication Patterns

### Producer-Consumer

Agent A produces artifacts that Agent B consumes:

```
Planner → plan.json → Developer
Developer → implementation/ → Reviewer
```

### Broadcast

One agent produces artifacts consumed by multiple agents:

```
Planner → plan.json → {Frontend Dev, Backend Dev, Tester}
```

### Aggregation

Multiple agents produce artifacts consumed by one:

```
{Frontend Dev, Backend Dev} → implementation/ → Reviewer
```

### Feedback Loop

Agent produces output, receives feedback, improves:

```
Developer → implementation → Reviewer → review.json → Developer (next iteration)
```

## System Prompt Best Practices

### 1. Single Responsibility

Each agent should have one clear job:

✅ Good:
```
You are a test engineer. You ONLY write and run tests.
You do NOT implement features or review code.
```

❌ Bad:
```
You are a developer. You implement code, write tests, review code, and document.
```

### 2. Explicit Input/Output

Clearly specify what files the agent reads and writes:

```
Inputs:
- artifacts/plan.json (required)
- artifacts/review.json (optional, if exists)

Outputs:
- artifacts/implementation/code.txt (your implementation)
- artifacts/implementation/files.json (list of files created)
```

### 3. Structured Output

Define exact JSON structure expected:

```json
{
  "required_field": "description of what goes here",
  "another_field": ["array", "of", "items"],
  "nested": {
    "structure": "when needed"
  }
}
```

### 4. Quality Standards

Include specific quality criteria:

```
Code quality standards:
- Follow language best practices
- Include error handling for all external calls
- Validate inputs at API boundaries
- Use descriptive variable names
- Comment complex logic
- Follow DRY principle
```

### 5. Completion Signals

Always include clear completion signal:

```
When your work is complete and meets all criteria, output:
<signal>AGENT_NAME_COMPLETE</signal>
```

### 6. Examples

Provide examples of good outputs:

```
Example output:
{
  "approved": true,
  "summary": "Implementation meets all acceptance criteria",
  "issues": [],
  "suggestions": [
    "Consider adding caching for frequently accessed data"
  ]
}
```

### 7. Constraints

Explicitly state what the agent should NOT do:

```
Constraints:
- Do NOT modify existing tests
- Do NOT change the public API
- Do NOT add new dependencies without justification
- Do NOT skip error handling
```

## Advanced Patterns

### Conditional Workflows

Use different workflows based on task complexity:

```yaml
# For simple tasks
simple_workflow:
  - dev
  - reviewer

# For complex tasks
complex_workflow:
  - planner
  - designer
  - dev
  - tester
  - reviewer
```

(Note: This requires orchestrator script enhancement)

### Multi-Phase Projects

Break large projects into phases:

```yaml
# Phase 1: Setup
phase1:
  - planner
  - scaffolder
  - reviewer

# Phase 2: Core Features
phase2:
  - planner
  - dev
  - tester
  - reviewer

# Phase 3: Polish
phase3:
  - performance-optimizer
  - documenter
  - reviewer
```

### Agent Specialization

Create highly specialized agents for specific domains:

```yaml
agents:
  security-auditor:
    systemPrompt: |
      You are a security specialist. Review code for:
      - SQL injection vulnerabilities
      - XSS vulnerabilities
      - Authentication/authorization issues
      - Sensitive data exposure
      - OWASP Top 10 vulnerabilities

  performance-optimizer:
    systemPrompt: |
      You are a performance engineer. Analyze code for:
      - N+1 query problems
      - Inefficient algorithms
      - Memory leaks
      - Unnecessary computations
      - Caching opportunities
```

## Troubleshooting Agent Design

### Agent Not Following Instructions

**Issue:** Agent does work outside its scope

**Solution:**
- Make constraints more explicit
- Add "You do NOT..." statements
- Simplify responsibilities
- Provide clear examples

### Agent Output Not Parseable

**Issue:** JSON output malformed or missing

**Solution:**
- Provide exact JSON schema
- Include output examples
- Request JSON code blocks
- Add validation instructions

### Agents Not Converging

**Issue:** Reviewer keeps rejecting, dev keeps failing

**Solution:**
- Review acceptance criteria (too strict?)
- Check if feedback is actionable
- Ensure dev can access review feedback
- Consider if task is achievable
- Increase max iterations if genuine progress

### Communication Breakdown

**Issue:** Agents not using artifacts correctly

**Solution:**
- Explicitly list input/output files
- Show example artifact contents
- Verify file paths are correct
- Check for file permission issues

## See Also

- `orchestrator-usage` skill - How to use orchestrator effectively
- `/orchestrator:configure` - Configure custom agents
- README.md - Full plugin documentation
