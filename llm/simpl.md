---
name: simpl
description: Simplifies code, its interfaces, and its boundaries by editing it
disable-model-invocation: true
---

Simplify the code written in this session, or what I point to here: $ARGUMENTS

Start with the boundaries, since fixing those often makes the code behind them unnecessary:

- Shrink interfaces: expose less, take fewer parameters and options, and hide details callers shouldn't need
- Give each module one clear job, and merge or inline the ones that don't earn their place
- Then delete what is left over, such as unused code, needless abstractions, and impossible error cases

Change interfaces freely and update their callers, but keep what the program does the same. Ask first if it would break something outside this repo or turn into a big redesign. If it is already simple, change nothing.
