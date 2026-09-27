# Project Review Standards

## Scoring Rubric (1-10)
- **10**: Perfect, no issues, follows project patterns, and includes appropriate tests.
- **8-9**: Minor cleanup needed, such as naming or unused code, with no logic flaws.
- **6-7**: Missing tests or contains minor logic, maintainability, or efficiency issues.
- **4-5**: Critical issues such as bugs, security flaws, or missing core requirements.
- **1-3**: Fundamental architecture issues, broken code, or major regressions.

## Critical Issues
- **Missing Tests**: Existing tests were deleted without replacement, or complex behavior was added without unit/integration tests.
- **Security**:
  - Hardcoded credentials, API keys, or tokens.
  - Improper base64 or PEM parsing, especially missing header/footer handling.
  - Unsafe SSL/TLS configuration.
- **Logic Bugs**: Null pointer risks, lazy-loading mistakes, race conditions, or incorrect concurrency handling.
- **Breaking Changes**: API or contract changes that break backward compatibility without versioning or migration guidance.

## Minor Issues And Improvements
- **Code Smell**: Unused imports, dead code, verbose logic, or commented-out code.
- **Style**: Inconsistent naming or missing documentation for public APIs when the project expects it.
- **Build**: SNAPSHOT dependencies left in release-ready branches.

## Positive Points
- Good refactoring or simplification.
- Appropriate use of design patterns such as double-checked locking when justified.
- Meaningful cleanup of technical debt.
