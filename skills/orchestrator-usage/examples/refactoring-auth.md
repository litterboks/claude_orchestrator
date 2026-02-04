# Example: Refactoring Authentication Module

Refactoring existing authentication code to improve maintainability.

## Task Prompt

```bash
/orchestrator:orchestrate "Refactor the authentication module in src/auth/:

CURRENT STATE:
- Authentication logic spread across multiple files
- No unit tests
- Secrets hardcoded in code
- Mixed concerns (validation, DB access, token generation in one function)
- File locations:
  - src/auth/login.js (200 lines, does everything)
  - src/auth/register.js (150 lines, duplicates validation)
  - src/middleware/auth.js (50 lines, basic middleware)

TARGET STATE:
- Separate concerns into focused modules:
  - auth/validation.ts - Input validation using Joi
  - auth/token.ts - JWT generation and verification
  - auth/password.ts - Bcrypt hashing and comparison
  - auth/middleware.ts - Express auth middleware
  - auth/service.ts - Orchestration layer
  - auth/routes.ts - Route definitions
- Environment variables for secrets (JWT_SECRET)
- Comprehensive unit tests (>90% coverage)
- Integration tests for full auth flow
- TypeScript migration (currently JavaScript)
- Documentation for each module

CONSTRAINTS:
- MUST maintain API compatibility (don't break existing endpoints)
- MUST migrate incrementally (both old and new code work during transition)
- MUST preserve existing user passwords (hash format unchanged)
- MUST keep same JWT token format (existing tokens still valid)

ACCEPTANCE CRITERIA:
- All existing endpoints still work unchanged
- Tests cover >90% of code
- Each module has single responsibility
- No hardcoded secrets
- Type safety with TypeScript
- Documentation complete
- Old code can be safely removed after verification

MIGRATION STRATEGY:
1. Create new modules alongside old code
2. Add tests for new modules
3. Update routes to use new modules (feature flag if needed)
4. Verify everything works
5. Remove old code

PRESERVE:
- POST /auth/register - User registration
- POST /auth/login - User login
- GET /auth/me - Get current user (requires auth)
- JWT token format and expiration (24h)"
```

## Why This Example is Different

Refactoring requires:
- Understanding existing code
- Maintaining compatibility
- Incremental migration strategy
- Comprehensive testing to prevent regressions

## Expected Plan

Planner would create:

1. **Analysis Phase**
   - Read existing auth files
   - Identify duplication and mixed concerns
   - Map current functionality to new structure

2. **New Module Creation**
   - Create separate concern modules
   - TypeScript interfaces
   - Environment variable setup

3. **Testing First**
   - Write tests for new modules before integration
   - Ensure new modules match old behavior

4. **Gradual Migration**
   - Create parallel implementation
   - Route to new code (with feature flag if needed)
   - Verify compatibility

5. **Cleanup**
   - Remove old code
   - Update documentation
   - Final testing

## Expected Workflow

**Iterations**: 3-5 (refactoring requires more care)

1. **Iteration 1**: Developer creates new modules
2. **Review 1**: Reviewer checks if API compatibility maintained
3. **Iteration 2**: Developer fixes compatibility issues
4. **Review 2**: Reviewer checks test coverage
5. **Iteration 3**: Developer adds missing tests
6. **Approval**

## New File Structure

```
src/auth/
├── legacy/
│   ├── login.js (preserved temporarily)
│   └── register.js (preserved temporarily)
├── validation.ts (new)
├── token.ts (new)
├── password.ts (new)
├── middleware.ts (refactored)
├── service.ts (new)
└── routes.ts (refactored)

tests/auth/
├── validation.test.ts
├── token.test.ts
├── password.test.ts
├── middleware.test.ts
├── service.test.ts
└── integration.test.ts
```

## Tips for Refactoring Tasks

1. **Document current state clearly**: Describe what exists now
2. **Specify constraints explicitly**: What must NOT change
3. **Define migration strategy**: How to transition safely
4. **Require high test coverage**: Refactoring without tests is dangerous
5. **Allow more iterations**: Refactoring often needs 3-5 cycles vs 2-3 for greenfield

## Common Pitfalls

**Issue**: Breaking existing API
- **Prevention**: Explicitly list what must stay compatible
- **Detection**: Integration tests for existing endpoints

**Issue**: Losing functionality during refactor
- **Prevention**: Comprehensive tests before removing old code
- **Detection**: Feature parity checklist

**Issue**: Premature deletion of old code
- **Prevention**: State migration strategy in prompt
- **Detection**: Keep old code until new code is proven

## Variations

### With Database Migration

```
Also refactor database access:
- Current: Direct Mongoose calls in route handlers
- Target: Repository pattern in auth/repository.ts
- Constraint: Don't change User schema
```

### With Feature Flags

```
Use feature flags for gradual rollout:
- Environment variable: USE_NEW_AUTH=true/false
- Default to false for safety
- Test both code paths
```

### Performance Optimization

```
While refactoring, also optimize:
- Add password caching for repeated checks
- Add token caching to reduce JWT verification
- Benchmark before and after
```

## See Also

- `web-api-blog.md` - Greenfield API example (contrast)
- `prompt-templates.md` - Refactoring prompt patterns
