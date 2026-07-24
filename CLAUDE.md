# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Admiral.cr is a Crystal shard: a compile-time DSL (`Admiral::Command`) for building command line interfaces. It has **no runtime dependencies** beyond the stdlib (`colorize`). Everything is driven by macros expanded at compile time — there is no reflection or runtime argument-spec registry.

## Commands

- `crystal spec` — run the full test suite.
- `crystal spec spec/admiral/flag_spec.cr` — run a single spec file.
- `crystal spec spec/admiral/flag_spec.cr:13` — run the example at a given line.
- `make ci` — run `spec` then `examples` (what CI runs; `.travis.yml` → `make ci`).
- `make examples` — compile and run every file in `examples/` as a smoke test.
- `make docs` — generate API docs into `docs/` (`crystal doc` output moved from `doc/`).

Crystal version: `.tool-versions` pins `1.1.0`; `shard.yml` declares `>= 0.36.0, ~> 1.0`.

There is no `spec_helper.cr`. Spec files `require "../fixtures/*"` directly; fixtures in `spec/fixtures/` are standalone command classes (each `require "../../src/admiral"`) exercised through `Command.run([...], output: io)` against a `File.tempfile` IO.

## Architecture

The whole library is one abstract class, `Admiral::Command` (`src/admiral/command.cr`), reopened across `src/admiral/command/*.cr`. Each concern (flags, arguments, sub-commands, help, version, rescue, runner) is a separate file that reopens the class and contributes macros.

### The `inherited` + `macro finished` pattern (central mechanism)

Every feature hooks `macro inherited` so that **each user subclass** of `Admiral::Command` gets its own private nested types — `struct Flags`, `struct Arguments`, `struct SubCommands` — each carrying a `SPECS` compile-time hash constant. This is why specs are per-command and not shared globally.

The DSL macros (`define_flag`, `define_argument`, `register_sub_command`, `define_help`, `define_version`) do two things:
1. Insert an entry into the relevant `SPECS` hash **and** reopen the nested struct to add a typed ivar + accessor.
2. Defer code generation that must see *all* specs (the `initialize`/`validate!` methods) to `macro finished`, which runs after the class body is fully parsed. Read `SPECS` iteration inside `finished`, not at macro-call time.

When editing a `define_*` macro, remember the split: per-call work goes in the macro body; per-class aggregate work goes in the `finished` block already present in that file's `inherited` hook.

### Parse pipeline

`Runner` (`command/runner.cr`) generates `self.run(*args)` → `new(...).parse_and_run`. `parse_and_run` (wrapped by `with_rescue`) runs a fixed order:

```
puts_version → puts_help → validate_flags! → validate_arguments! → dispatch sub-command OR run
```

`puts_version`/`puts_help` are no-op stubs by default and are *overridden* by `define_version`/`define_help` to short-circuit with `exit` when their flag is present.

### `@argv` is consumed destructively

`@argv` is an `Admiral::ArgumentList` (= `Array(Admiral::StringValue)`). Parsing **mutates** it: flag parsing (`command/flag.cr`) and argument parsing (`command/argument.cr`) call `@argv.delete_at` as they match values. Ordering matters — flags are validated/consumed before positional arguments, and whatever remains after named arguments becomes `arguments.rest` (the `@__rest__` array). `--` marks end-of-flags; a token matching a registered sub-command name also stops flag scanning. If you add parsing logic, preserve this consume-as-you-go contract or downstream stages will see the wrong tokens.

Short flags are pre-expanded in `expand_short_flags` (`command.cr`): `-abc` → `-a -b -c`, with `=value` attaching to the last.

### Type conversion protocol (`StringValue`)

`Admiral::StringValue` (`string_value.cr`) wraps a raw arg `String` and delegates every `String` method to it. Any type usable as a flag/argument must define `.new(value : ::Admiral::StringValue)`. Built-in conversions for `Bool`/`Int*`/`UInt*`/`Float*`/`String`, plus `Array(T)`/`Set(T)` (enumerable/multi-value flags), live in `src/core_ext/types.cr`. To support a custom type as a flag/argument, define such a constructor — no registration needed.

### Sub-commands

`register_sub_command name : Type` records a nested `SubCommands::SPECS` entry. At runtime `SubCommands.locate` matches the first argv token by name/short and `sub(...)` re-invokes the child class' `.run`, passing `self` as `parent`. The parent's IOs and a composed `program_name` ("parent child") propagate to the child (`Command#initialize`).

### IO indirection

Commands never touch `STDOUT`/`STDERR`/`STDIN` directly. Use the instance helpers `puts`/`print`/`error`/`print_error`/`gets`/`panic` (`command.cr`), which route to `@output_io`/`@error_io`/`@input_io`. This is what makes specs capture output into a tempfile IO. Keep new output going through these helpers.

### Rescue

`rescue_from Klass do |e| ... end` (`command/rescue.cr`) wraps `parse_and_run` by redefining `with_rescue` and chaining `previous_def`, so multiple `rescue_from` declarations stack. The runner installs a default `rescue_from ::Admiral::Error` that `panic`s the message in red.
