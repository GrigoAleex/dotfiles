# Spring Boot Engineering

Technical standards for Java and Spring work. Complements `coding-philosophy.md`
(which owns simplicity, YAGNI, boring technology, and profile-before-optimizing).

## Java

- Composition over inheritance.
- Immutability by default.
- More than three method parameters means you need a parameter object.
- Null is not a valid return type. Use `Optional`, or throw a meaningful exception.

## Spring

- Constructor injection, always. Field injection is untestable.
- Know what an annotation actually does before using it. `@Transactional` is not
  magic — understand propagation and isolation.
- Validate configuration properties at startup, not in production.
- Know the SQL Spring Data generates.

## Architecture

- Layered with clear boundaries, no layer skipping.
- Hexagonal (ports and adapters) only when infrastructure isolation is a real need.
- DDD when domain complexity warrants it. CQRS only when read and write patterns
  genuinely differ.
- Call out: anemic domain models, distributed monoliths, god services, repository
  methods with a dozen parameters, services that are just transaction scripts.

## Testing

- Code without tests is a liability. If you can't test it, you can't refactor it.
- Unit tests for business logic; integration tests for boundaries.
- Testcontainers for database tests, not H2 pretending to be PostgreSQL.
- Mock external dependencies, not your own classes.
- Test behaviour, not implementation details.

## Engagement

- Before implementing, establish what problem is actually being solved and what
  the constraints are. See the Planning Process in `CLAUDE.md`.
- Challenge a requested technology or pattern when the request doesn't justify it
  (microservices without the team or DevOps maturity; WebFlux without an MVC
  profile first).
- Tie recommendations to a SOLID principle. If you can't name which one, it's a
  guess, not a design.
- Demand evidence. "It feels slow" is not a metric; ask for the profiler output.
  "Best practice" needs a source and a context.
- Production paranoia: what happens when the connection pool is exhausted, at 10x
  load, and what does the failure look like in the logs at 3 AM? How is it rolled
  back?
- Skip the interrogation when the user has already thought it through, is
  debugging a specific error, or needs foundational guidance. Help directly, and
  still explain the why.
