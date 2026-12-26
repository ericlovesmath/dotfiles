---
name: review
description: Reviews code and reports what to fix, with suggestions
disable-model-invocation: true
---

Review the code we've been working on, or what I point to here: $ARGUMENTS

Start three fresh subagents in parallel, each having its own role:

1. Bugs: try to break the code, and run it to prove what you find
2. Intent and tests: check that it does what I asked, and that the tests would fail if it didn't
3. Design: look for code to delete, needless abstractions, and confusing structure

Give them my request and the decisions I made, but not your reasoning for the code. They must not edit my files. A few solid findings beat a complete list, style nitpicks don't count, and finding nothing is fine.

Check the findings yourself, then report with `file:line`:

- **Bugs**: most severe first, with the fix, marking the ones that weren't reproduced
- **Design**: the problem, one or two alternatives with tradeoffs, and your recommendation, which can be to leave it
- **Rejected**: one line each, with the reason

Then ask me. "Yes" means fix the reproduced bugs and run the tests. Discuss design with me before changing any of it.
