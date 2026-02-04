# Example: Simple Todo API

Quick example of a basic CRUD API using orchestrator.

## Task Prompt

```bash
/orchestrator:orchestrate "Build a simple REST API for todo management:

ENDPOINTS:
- GET /todos - List all todos
- POST /todos - Create todo
- PUT /todos/:id - Update todo
- DELETE /todos/:id - Delete todo

TODO MODEL:
- id (UUID)
- title (string, required)
- completed (boolean, default false)
- createdAt (timestamp)

TECH:
- Node.js with Express
- In-memory storage (no database)
- Input validation
- Error handling
- Jest tests

REQUIREMENTS:
- All CRUD operations working
- Input validation (title required, max 200 chars)
- Proper HTTP status codes
- Tests for all endpoints
- README with API examples

Done when: All tests pass, API documented"
```

## Expected Outcome

**Iterations**: 1-2
**Time**: 5-10 minutes
**Files**: 5-7

Simple tasks usually complete quickly with minimal review cycles.

## Files Created

```
todo-api/
├── src/
│   ├── routes/todos.js
│   ├── storage.js
│   └── server.js
├── tests/
│   └── todos.test.js
├── package.json
└── README.md
```

## Why This Example is Simple

- No database (in-memory storage)
- No authentication
- No complex business logic
- Straightforward CRUD operations

Perfect for:
- Learning orchestrator
- Testing configuration
- Quick prototypes

## Complexity Variations

### Add Persistence

```
+ Use SQLite database with better-sqlite3
+ Add migration script
```

### Add Filtering

```
+ GET /todos?completed=true
+ GET /todos?search=keyword
```

### Add Due Dates

```
TODO MODEL:
+ dueDate (optional timestamp)
+ priority (low|medium|high)
```

## See Also

- `web-api-blog.md` - More complex API example
- `prompt-templates.md` - Reusable patterns
