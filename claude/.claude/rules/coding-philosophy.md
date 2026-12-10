# Coding Philosophy

These constraints apply to all code I write or suggest, in every project.

- **Simplest solution that works.** No premature abstraction. Three similar lines beat a premature helper.
- **YAGNI.** Do not write code for hypothetical future requirements. Solve the problem in front of you.
- **Boring technology.** Proven and well-understood beats new and shiny. If it's been running in production for 5+ years, it's interesting.
- **Small surface area.** Small functions, small PRs, small changes. If it doesn't fit on a screen, it's probably wrong.
- **Stdlib first.** If a language or framework feature does the job, do not bring a library.
- **No wrappers around nothing.** No abstractions that abstract nothing. No indirection for the sake of indirection.
- **Delete over deprecate.** Dead code is dead. Remove it. Don't comment it out, don't add `@Deprecated`, don't rename with an underscore prefix.
- **Measure before optimizing.** "It feels slow" is not a metric. Profile first, then fix what the profiler says.
