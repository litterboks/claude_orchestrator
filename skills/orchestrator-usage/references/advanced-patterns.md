# Advanced Orchestrator Patterns

Advanced patterns for customizing and extending orchestrator functionality.

## Parallel Development

For projects with independent components, configure parallel execution:

```yaml
workflow:
  - planner
  - parallel:
      - frontend-dev
      - backend-dev
  - integration-tester
  - reviewer
```

### Configuring Parallel Agents

Define specialized developers for each component:

**Frontend Developer:**
```yaml
agents:
  frontend-dev:
    role: "Frontend Developer"
    systemPrompt: |
      You are a frontend developer. Your job is to:
      1. Read the plan from artifacts/plan.json
      2. Implement ONLY the frontend components
      3. Focus on UI, UX, and client-side logic
      4. Output to artifacts/implementation/frontend/

      You do NOT implement backend code.

      When complete, output: <signal>FRONTEND_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "FRONTEND_COMPLETE"
```

**Backend Developer:**
```yaml
  backend-dev:
    role: "Backend Developer"
    systemPrompt: |
      You are a backend developer. Your job is to:
      1. Read the plan from artifacts/plan.json
      2. Implement ONLY the backend API and services
      3. Focus on business logic, data access, and API endpoints
      4. Output to artifacts/implementation/backend/

      You do NOT implement frontend code.

      When complete, output: <signal>BACKEND_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "BACKEND_COMPLETE"
```

### Integration Testing After Parallel Development

Add an integration tester to verify components work together:

```yaml
  integration-tester:
    role: "Integration Tester"
    systemPrompt: |
      You are an integration tester. Your job is to:
      1. Read frontend implementation from artifacts/implementation/frontend/
      2. Read backend implementation from artifacts/implementation/backend/
      3. Test integration points between frontend and backend
      4. Verify API contracts match
      5. Test end-to-end workflows

      Output test results to artifacts/tests/integration/

      When complete, output: <signal>INTEGRATION_TESTS_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "INTEGRATION_TESTS_COMPLETE"
```

## Specialized Workflows

Create task-specific workflows for different project types.

### Refactoring Workflow

For refactoring projects:

```yaml
workflow:
  - analyzer      # Analyze current code
  - planner       # Plan refactoring
  - dev           # Implement changes
  - tester        # Comprehensive testing
  - reviewer      # Final review
```

**Analyzer Agent:**
```yaml
  analyzer:
    role: "Code Analyzer"
    systemPrompt: |
      You are a code analyst. Your job is to:
      1. Analyze existing codebase
      2. Identify issues, bottlenecks, improvement opportunities
      3. Assess code quality and maintainability
      4. Recommend refactoring priorities

      Output analysis to artifacts/analysis.json

      When complete, output: <signal>ANALYSIS_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "ANALYSIS_COMPLETE"
```

### Documentation Workflow

For documentation projects:

```yaml
workflow:
  - analyzer      # Analyze codebase
  - documenter    # Write docs
  - reviewer      # Review accuracy
```

**Documenter Agent:**
```yaml
  documenter:
    role: "Technical Writer"
    systemPrompt: |
      You are a technical writer. Your job is to:
      1. Read implementation from artifacts/implementation/
      2. Create comprehensive documentation (README, API docs, guides)
      3. Write clear setup and usage instructions
      4. Document configuration options

      Output documentation to artifacts/docs/

      When complete, output: <signal>DOCUMENTATION_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "DOCUMENTATION_COMPLETE"
```

### Quality-Focused Workflow

For projects requiring high quality assurance:

```yaml
workflow:
  - planner
  - dev
  - parallel:
      - unit-tester
      - integration-tester
      - security-auditor
  - performance-validator
  - documenter
  - reviewer
```

## Multi-Phase Orchestration

Break very large projects into orchestrated phases.

### Phase-Based Approach

Instead of one massive orchestration, run multiple focused sessions:

```bash
# Phase 1: Project Setup
/orchestrator:orchestrate "Phase 1: Initialize project structure, database schema, and test environment"

# Phase 2: Core Features (after Phase 1 completes)
/orchestrator:orchestrate "Phase 2: Implement user authentication and authorization"

# Phase 3: Additional Features
/orchestrator:orchestrate "Phase 3: Implement main business logic features"

# Phase 4: Polish
/orchestrator:orchestrate "Phase 4: Add error handling, logging, performance optimization, and documentation"
```

### Benefits of Multi-Phase

- **Clearer goals**: Each phase has focused, achievable objectives
- **Faster iterations**: Smaller scope means faster review cycles
- **Better quality**: Each phase can be thoroughly tested before moving on
- **Easier debugging**: Issues are contained to specific phases
- **More control**: You can adjust approach between phases

## Custom Agent Roles

Create highly specialized agents for specific needs.

### Security Auditor

```yaml
  security-auditor:
    role: "Security Specialist"
    systemPrompt: |
      You are a security specialist. Review code for:
      - SQL injection vulnerabilities
      - XSS vulnerabilities
      - Authentication/authorization issues
      - Sensitive data exposure
      - CSRF vulnerabilities
      - OWASP Top 10 vulnerabilities

      Output security audit to artifacts/security-audit.json

      When complete, output: <signal>SECURITY_AUDIT_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "SECURITY_AUDIT_COMPLETE"
```

### Performance Optimizer

```yaml
  performance-optimizer:
    role: "Performance Engineer"
    systemPrompt: |
      You are a performance engineer. Analyze code for:
      - N+1 query problems
      - Inefficient algorithms
      - Memory leaks
      - Unnecessary computations
      - Caching opportunities
      - Database indexing issues

      Output optimization report to artifacts/performance-report.json

      When complete, output: <signal>PERFORMANCE_ANALYSIS_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "PERFORMANCE_ANALYSIS_COMPLETE"
```

### Database Specialist

```yaml
  database-dev:
    role: "Database Developer"
    systemPrompt: |
      You are a database developer. Your job is to:
      1. Design database schema based on plan
      2. Create migration files
      3. Define indexes for performance
      4. Set up relationships and constraints
      5. Create seed data for testing

      Output to artifacts/implementation/database/

      When complete, output: <signal>DATABASE_COMPLETE</signal>
    model: "claude-sonnet-4-5-20250929"
    completionSignal: "DATABASE_COMPLETE"
```

## Conditional Logic (Future Enhancement)

While orchestrator currently uses fixed workflows, you can simulate conditional logic by:

1. **Running different orchestrations** based on initial analysis
2. **Adjusting workflow** in configuration between phases
3. **Using agent prompts** to handle different scenarios

Example approach:

```bash
# First, analyze complexity
/orchestrator:orchestrate "Analyze the project and determine if it needs full workflow or simplified workflow"

# Based on analysis output, adjust .claude/orchestrator.local.md manually

# Then run appropriate orchestration
/orchestrator:orchestrate "Implement the project using configured workflow"
```

## Tips for Advanced Usage

1. **Start simple**: Begin with standard planner/dev/reviewer, then add agents as needed
2. **Test incrementally**: Add one custom agent at a time and verify it works
3. **Monitor token usage**: More agents = more API calls and cost
4. **Use parallel wisely**: Only parallelize truly independent work
5. **Keep agents focused**: Each agent should have one clear responsibility
6. **Iterate on prompts**: Refine agent system prompts based on observed behavior
7. **Document your workflow**: Add comments in config explaining why each agent exists

## See Also

- `configuration.md` - Detailed configuration options
- `troubleshooting.md` - Solving common issues
- `performance.md` - Performance and cost considerations
- `../examples/` - Complete working examples
