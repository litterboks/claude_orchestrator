# Prompt Templates

Reusable prompt patterns for common orchestration scenarios.

## Template Structure

Good prompts include:

1. **What to build** - Clear description
2. **Requirements** - Specific features and functionality
3. **Tech stack** - Languages, frameworks, libraries
4. **Acceptance criteria** - What "done" means
5. **Constraints** - What NOT to do or change

## REST API Template

```
Build a REST API for [DOMAIN] with:

ENDPOINTS:
- [METHOD] [PATH] - [Description] ([auth requirements])
- [METHOD] [PATH] - [Description]
...

DATA MODELS:
- [Model]: [field] ([type], [constraints]), [field2]...
...

REQUIREMENTS:
- [Framework] with [Language]
- [Database] with [ORM]
- [Authentication method]
- Input validation using [Library]
- Error handling middleware
- [Testing framework] tests (>[COVERAGE]% coverage)
- API documentation
- README with setup instructions

TECH CONSTRAINTS:
- [Runtime] [version]+
- Environment variables for secrets
- [Additional constraints]

ACCEPTANCE CRITERIA:
- All endpoints working and tested
- Proper HTTP status codes
- Error responses in consistent format
- Tests pass with >[COVERAGE]% coverage
- Can run with [setup commands]

OUTPUT QUALITY:
- [Specific quality requirements]
```

### Example Filled Template

```bash
/orchestrator:orchestrate "Build a REST API for library management with:

ENDPOINTS:
- POST /books - Add new book (admin only)
- GET /books - List all books (public)
- POST /loans - Borrow book (authenticated)
- PUT /loans/:id/return - Return book (authenticated)

DATA MODELS:
- Book: title (string, required), author (string), isbn (string, unique), available (boolean)
- Loan: bookId (ref), userId (ref), borrowedAt (date), returnedAt (date, nullable)
- User: email (unique), role (admin|member)

REQUIREMENTS:
- Express.js with TypeScript
- PostgreSQL with Prisma
- JWT authentication
- Input validation using Zod
- Error handling middleware
- Jest tests (>85% coverage)
- Swagger documentation
- README with setup instructions

TECH CONSTRAINTS:
- Node.js 20+
- Environment variables for DB connection and JWT secret

ACCEPTANCE CRITERIA:
- All endpoints working and tested
- Admin-only routes protected
- Books can't be borrowed if unavailable
- Loan history tracked
- Tests pass with >85% coverage

OUTPUT QUALITY:
- Type-safe with TypeScript
- Database migrations included
- Error messages user-friendly"
```

## CLI Tool Template

```
Build a CLI tool for [PURPOSE] with:

FEATURES:
- [Feature 1]
- [Feature 2]
- [Feature 3]

TECH STACK:
- [Language] with [CLI framework]
- [Key libraries]

CLI INTERFACE:
- [command] [subcommand] [options]
- Options:
  --[option] - [description]
  --[option] <value> - [description]

ACCEPTANCE CRITERIA:
- [Criteria 1]
- [Criteria 2]
- Unit tests (>[COVERAGE]% coverage)
- Installable via [package manager]
- README with usage examples

EXAMPLE USAGE:
```bash
[example command 1]
[example command 2]
```

OUTPUT QUALITY:
- [UX requirements: colors, progress, errors]
```

## Refactoring Template

```
Refactor [MODULE/COMPONENT] in [LOCATION]:

CURRENT STATE:
- [Problem 1]
- [Problem 2]
- File locations: [list files]

TARGET STATE:
- [Desired structure]
- [Quality improvements]
- [New organization]

CONSTRAINTS:
- MUST maintain [compatibility requirements]
- MUST preserve [existing behavior]
- MUST migrate incrementally

ACCEPTANCE CRITERIA:
- [Existing functionality] still works
- Tests cover >[COVERAGE]% of code
- [Quality metric] improved
- Documentation updated

MIGRATION STRATEGY:
1. [Step 1]
2. [Step 2]
3. [Step 3]

PRESERVE:
- [API endpoint/function to keep unchanged]
- [Data format to maintain]
```

## Testing Template

```
Add comprehensive tests to [PROJECT]:

CURRENT STATE:
- [Current test coverage]
- [Existing test files]

TEST REQUIREMENTS:
- Unit tests for [components/modules]
- Integration tests for [workflows/endpoints]
- Edge case testing for [scenarios]
- Test coverage >[PERCENTAGE]%

TESTING FRAMEWORK:
- [Framework] (e.g., Jest, PyTest, Go test)
- [Mocking library if needed]
- [Coverage tool]

ACCEPTANCE CRITERIA:
- All [components] have unit tests
- All [endpoints/workflows] have integration tests
- Edge cases covered: [list scenarios]
- Coverage >[PERCENTAGE]%
- Tests run in CI/CD

TEST QUALITY:
- Clear test names (describe what they test)
- Arrange-Act-Assert pattern
- Mock external dependencies
- Fast execution (<[TIME] seconds)
```

## Documentation Template

```
Create comprehensive documentation for [PROJECT]:

DOCUMENTATION TYPES:
- README.md - Overview, quick start, installation
- API.md - API reference (if applicable)
- SETUP.md - Detailed setup and configuration
- ARCHITECTURE.md - Technical architecture
- CONTRIBUTING.md - Contribution guidelines (if open source)

CONTENT REQUIREMENTS:
- Clear, concise writing
- Code examples for common use cases
- Diagrams for architecture (ASCII or Mermaid)
- Troubleshooting section
- Links to related resources

TARGET AUDIENCE:
- [Developers/users/admins]
- Skill level: [beginner/intermediate/advanced]

ACCEPTANCE CRITERIA:
- All sections complete
- Examples tested and working
- No typos or broken links
- Diagrams render correctly

TONE:
- [Professional/friendly/technical]
```

## Migration Template

```
Migrate [PROJECT] from [OLD TECH] to [NEW TECH]:

CURRENT STATE:
- [Technology stack]
- [File structure]
- [Dependencies]

TARGET STATE:
- [New technology stack]
- [New structure if changing]
- [New dependencies]

MIGRATION REQUIREMENTS:
- [Feature parity with current]
- [Performance requirements]
- [Backward compatibility needs]

MIGRATION STRATEGY:
1. [Phase 1]
2. [Phase 2]
3. [Phase 3]

CONSTRAINTS:
- [Downtime acceptable?]
- [Data migration needs]
- [Rollback plan]

ACCEPTANCE CRITERIA:
- All features working in [NEW TECH]
- Performance equal or better
- Tests migrated and passing
- Documentation updated

TESTING APPROACH:
- Parallel testing (old vs new)
- Gradual rollout if applicable
- Rollback plan tested
```

## Prompt Building Tips

### 1. Start General, Add Specifics

```
Level 1: "Build a todo API"
Level 2: "Build a todo API with Express and MongoDB"
Level 3: "Build a todo API with Express, MongoDB, JWT auth, validation, tests"
Level 4: [Full template with all details]
```

### 2. Use Examples

Include concrete examples of:
- API requests/responses
- CLI commands
- Input/output formats
- Error messages

### 3. Define "Done"

Always include acceptance criteria:
```
ACCEPTANCE CRITERIA:
- [Feature X] works as specified
- Tests pass with >[N]% coverage
- Documentation complete
- Can [deploy/run/install] with [commands]
```

### 4. Specify Tech Stack

Explicit is better than implicit:
```
Good: "Express.js with TypeScript, MongoDB with Mongoose"
Bad: "Node.js framework and NoSQL database"
```

### 5. Set Quality Standards

```
OUTPUT QUALITY:
- Production-ready code
- Clear variable names
- Error handling for edge cases
- Comments for complex logic
```

## Combining Templates

Mix templates for complex projects:

```bash
/orchestrator:orchestrate "
[REST API Template for backend]

[CLI Tool Template for admin interface]

INTEGRATION:
- CLI uses API for all operations
- Shared types between API and CLI
- Unified error handling

[Testing Template for both]
"
```

## Iteration Prompts

For follow-up orchestrations:

```bash
# Phase 1
/orchestrator:orchestrate "[Initial feature set]"

# Phase 2 (after Phase 1 completes)
/orchestrator:orchestrate "Building on the [previous work]:

ADD:
- [New features]

MAINTAIN:
- [Existing functionality]
- [API compatibility]

REQUIREMENTS:
[Phase 2 specific requirements]"
```

## Quick Reference

**Minimum viable prompt:**
```
Build [WHAT] with [TECH].

Requirements: [LIST]

Done when: [CRITERIA]
```

**Recommended prompt:**
```
Build [WHAT] with:

[DETAILED SPEC]

TECH: [STACK]

ACCEPTANCE CRITERIA:
[CRITERIA]
```

**Comprehensive prompt:**
```
[Use full template from above]
```

## See Also

- `web-api-blog.md` - See template in action
- `cli-log-analyzer.md` - CLI tool example
- `refactoring-auth.md` - Refactoring example
