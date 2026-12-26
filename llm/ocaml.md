---
name: ocaml
description: Use when the task involves writing OCaml code, contains OCaml style and design preferences
---

# OCaml Style Preferences

These are guidelines, not hard rules. The project's existing conventions come first, including its standard library (`Base`/`Core` or `Stdlib`), error handling, and test framework.

## Design

- Make invalid states unrepresentable
- For nontrivial modules, design the `.mli` first, expose few functions, and make types abstract when they have invariants to protect
- Avoid functions with many parameters, use variants over boolean flags, and label arguments that are easy to mix up
- Avoid passing around large records whose fields are rarely used

## Code

- Prefer immutable data and pure functions over refs and mutation
- Avoid folding over a large state when `List.concat_map` or something similar would do
- Annotate the types of toplevel functions
- Match every constructor of the project's own variants instead of using a catch-all `_`, so that the compiler catches new cases
- Prefer shadowing a variable if the old value will not be reused

## Checking

- Run `dune build` and `dune test` after changes, and format the files you changed if the project has an `.ocamlformat`
- Read expect test diffs before running `dune promote`, never promote just to make tests pass
- Fix warnings instead of disabling them
