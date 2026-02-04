# Example: Blog REST API

Complete example of using orchestrator to build a blog management REST API.

## Task Prompt

```bash
/orchestrator:orchestrate "Build a REST API for blog management with:

ENDPOINTS:
- POST /posts - Create new post (auth required)
- GET /posts - List all posts (paginated, public)
- GET /posts/:id - Get single post (public)
- PUT /posts/:id - Update post (auth required, author only)
- DELETE /posts/:id - Delete post (auth required, author only)
- POST /auth/register - User registration
- POST /auth/login - User login (returns JWT)

REQUIREMENTS:
- Express.js with TypeScript
- MongoDB with Mongoose
- JWT authentication with bcrypt password hashing
- Input validation using Joi
- Error handling middleware
- Request logging with Morgan
- CORS enabled
- Rate limiting (100 requests per 15 minutes)
- Unit tests with Jest (>80% coverage)
- Integration tests for all endpoints
- OpenAPI 3.0 documentation
- README with setup instructions

DATA MODELS:
- User: email (unique), password (hashed), name, createdAt
- Post: title, content, author (ref to User), createdAt, updatedAt

ACCEPTANCE CRITERIA:
- All endpoints working and tested
- Authentication properly secured
- Input validation on all endpoints
- Proper HTTP status codes (201, 200, 400, 401, 403, 404, 500)
- Error responses are consistent JSON format
- Tests pass with >80% coverage
- API documented with examples
- Can run with npm install && npm start

TECH CONSTRAINTS:
- Node.js 18+
- Use ES modules (import/export)
- Environment variables for secrets (JWT_SECRET, MONGO_URI)
- Docker-compose for MongoDB during development"
```

## Expected Workflow

1. **Planner** (Iteration 1)
   - Creates detailed implementation plan
   - Identifies all files needed (routes, models, middleware, tests)
   - Defines step-by-step implementation order
   - Sets clear acceptance criteria

2. **Developer** (Iteration 1)
   - Sets up project structure
   - Implements models, routes, middleware
   - Adds authentication and validation
   - Writes basic tests

3. **Reviewer** (Iteration 1)
   - Reviews implementation
   - Likely finds issues:
     - Missing integration tests
     - Incomplete error handling
     - Missing rate limiting configuration

4. **Developer** (Iteration 2)
   - Fixes identified issues
   - Adds missing tests
   - Improves error handling
   - Adds rate limiting

5. **Reviewer** (Iteration 2)
   - Approves if all criteria met
   - Or identifies remaining issues

## Expected Artifacts

After completion:

```
.claude/orchestrator/artifacts/
├── plan.json                          # Implementation plan
├── review.json                        # Final review
├── implementation/
│   └── dev_output.txt                 # All code and files
└── status.json                        # Final status
```

## Implementation Structure

The developer would create:

```
blog-api/
├── src/
│   ├── models/
│   │   ├── User.ts
│   │   └── Post.ts
│   ├── routes/
│   │   ├── auth.ts
│   │   └── posts.ts
│   ├── middleware/
│   │   ├── auth.ts
│   │   ├── errorHandler.ts
│   │   └── validation.ts
│   ├── utils/
│   │   └── jwt.ts
│   ├── app.ts
│   └── server.ts
├── tests/
│   ├── unit/
│   │   ├── models.test.ts
│   │   └── middleware.test.ts
│   └── integration/
│       ├── auth.test.ts
│       └── posts.test.ts
├── .env.example
├── .gitignore
├── package.json
├── tsconfig.json
├── jest.config.js
├── docker-compose.yml
├── openapi.yaml
└── README.md
```

## Estimated Metrics

- **Iterations**: 2-3
- **Time**: 15-30 minutes
- **Files created**: ~20
- **Lines of code**: ~1,500-2,000
- **Test coverage**: 80-90%

## Tips for This Type of Project

1. **Be specific about tech stack**: Mentioning Express, MongoDB, Joi, etc. prevents planner from having to guess

2. **Define data models upfront**: Saves iteration cycles by giving clear structure

3. **List all endpoints explicitly**: Prevents missing functionality

4. **Include non-functional requirements**: Rate limiting, logging, CORS often forgotten

5. **Specify test requirements**: If you want >80% coverage, state it upfront

6. **Mention deployment considerations**: Docker-compose, environment variables, etc.

## Common Issues and Solutions

**Issue**: Missing authentication middleware
- **Cause**: Acceptance criteria didn't explicitly require auth on protected routes
- **Solution**: List protected routes explicitly in prompt

**Issue**: Tests don't cover edge cases
- **Cause**: "Write tests" is too vague
- **Solution**: Specify test types (unit, integration, >80% coverage)

**Issue**: Inconsistent error responses
- **Cause**: Error handling not specified
- **Solution**: Define error response format in prompt

## Variations

### Add Database Seeding

Add to prompt:
```
- Database seeding script for development data
- Sample users and posts for testing
```

### Add Pagination and Filtering

Add to prompt:
```
- GET /posts supports pagination (?page=1&limit=10)
- GET /posts supports filtering (?author=userId)
- GET /posts supports sorting (?sort=createdAt:desc)
```

### Add Image Upload

Add to prompt:
```
- POST /posts supports image upload (multipart/form-data)
- Images stored in uploads/ directory
- Image URLs included in post responses
```

## See Also

- `todo-api.md` - Simpler API example
- `cli-log-analyzer.md` - CLI tool example
- `refactoring-auth.md` - Refactoring example
