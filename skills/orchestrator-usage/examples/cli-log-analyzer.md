# Example: CLI Log Analyzer

Build a command-line tool for analyzing server log files.

## Task Prompt

```bash
/orchestrator:orchestrate "Build a CLI tool for analyzing server log files with:

FEATURES:
- Parse Apache and Nginx log formats
- Extract error messages and warnings
- Generate statistics (error counts, status codes, top URLs)
- Filter by date range, log level, status code
- Output as JSON or formatted table
- Support multiple input files
- Progress indicator for large files

TECH STACK:
- Node.js with TypeScript
- Commander.js for CLI framework
- Regex-based log parsing
- cli-table3 for table formatting
- ora for progress spinners
- chalk for colored output
- Jest for testing

CLI INTERFACE:
- analyze --file <path> [options]
- Options:
  --format (json|table) - Output format
  --level (error|warning|info) - Filter by log level
  --status <code> - Filter by HTTP status code
  --start-date <date> - Start of date range
  --end-date <date> - End of date range
  --top <n> - Show top N URLs

ACCEPTANCE CRITERIA:
- Correctly parses Apache Common Log Format
- Correctly parses Nginx default format
- Handles malformed log lines gracefully
- Fast processing (>10000 lines/second)
- Progress indicator for files >1MB
- Unit tests for parsers (>90% coverage)
- Integration tests for CLI commands
- Installable via npm (package as binary)
- README with usage examples

EXAMPLE USAGE:
```bash
log-analyzer analyze --file access.log --format table --level error
log-analyzer analyze --file access.log --status 404 --top 10
```

OUTPUT QUALITY:
- Colored output (errors in red, warnings in yellow)
- Clear progress indicators
- Human-readable error messages
- Helpful usage information"
```

## Expected Plan

The planner would create steps like:

1. **Project Setup**
   - Initialize Node.js + TypeScript project
   - Install dependencies
   - Configure Jest

2. **Log Parsing**
   - Create log parsers for Apache and Nginx formats
   - Regex patterns for extracting fields
   - Handle malformed lines

3. **CLI Framework**
   - Set up Commander.js
   - Define commands and options
   - Input validation

4. **Analysis Logic**
   - Statistics calculation
   - Filtering by criteria
   - Top N analysis

5. **Output Formatting**
   - JSON formatter
   - Table formatter
   - Colored output

6. **Progress Indicators**
   - File size detection
   - Progress bar for large files

7. **Testing**
   - Unit tests for parsers
   - Integration tests for CLI
   - Sample log files for testing

8. **Packaging**
   - npm binary configuration
   - Shebang for executable
   - Installation instructions

## Expected Workflow

**Iterations**: 2-3

1. Developer implements core functionality
2. Reviewer identifies missing edge cases or error handling
3. Developer adds fixes
4. Approval

## Files Created

```
log-analyzer/
├── src/
│   ├── parsers/
│   │   ├── apache.ts
│   │   └── nginx.ts
│   ├── analyzers/
│   │   └── stats.ts
│   ├── formatters/
│   │   ├── json.ts
│   │   └── table.ts
│   ├── cli.ts
│   └── index.ts
├── tests/
│   ├── parsers.test.ts
│   ├── analyzers.test.ts
│   └── cli.test.ts
├── fixtures/
│   ├── sample-apache.log
│   └── sample-nginx.log
├── package.json
├── tsconfig.json
├── jest.config.js
└── README.md
```

## Tips

1. **Provide log format examples**: Include sample log lines in prompt
2. **Specify performance requirements**: "Process >10000 lines/second"
3. **Define edge cases**: Malformed lines, empty files, very large files
4. **Include usage examples**: Show exact command-line syntax wanted
5. **Mention UX requirements**: Progress bars, colors, error messages

## Common Issues

- **Issue**: Parser doesn't handle all log format variations
  - **Fix**: Provide more example log lines in prompt

- **Issue**: No progress indicator for large files
  - **Fix**: Explicitly require it in acceptance criteria

- **Issue**: Error messages are unclear
  - **Fix**: Specify error message quality requirements

## See Also

- `web-api-blog.md` - Web API example
- `prompt-templates.md` - Reusable prompt patterns
