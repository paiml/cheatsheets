# Design by Provable Contracts recap: ladder, generate, check

![Design by Provable Contracts recap cheat sheet from Pragmatic AI Labs: four steps scaffold, prove, test, status, with generators for each contract, the proof rungs, status flags and tool checks.](dbc-recap-cheat-sheet.png)

The proof rungs from the course ladder table, and the commands that run each one.
Download: [PDF](dbc-recap-cheat-sheet.pdf) · [PNG](dbc-recap-cheat-sheet.png)

## Generate from a contract
Most take one contract. codegen takes a directory.

| Command | What it does |
|---|---|
| `pv scaffold <contract>` | Rust trait and test scaffolding |
| `pv codegen contracts` | debug_assert! from the YAML |
| `pv kani <contract>` | Kani proof harnesses |
| `pv probar <contract>` | probar property tests |
| `pv lean <contract>` | Lean 4 definitions and theorem stubs |

## The ladder
Commands for each rung, and the status card.

| Command | What it does |
|---|---|
| `cargo build` | L1: types align, syntax valid |
| `cargo test` | L3: invariant on sampled inputs |
| `cargo kani` | L4: no counterexample in the bound |
| `pv lean <contract>` | L5: theorem stubs for each contract |
| `pv proof-status` | L1 to L5 status on one card |

## Read the status
One report per run, as text or JSON.

| Command | What it does |
|---|---|
| `pv proof-status` | levels for every contract |
| `pv proof-status --format json` | the same report as JSON |
| `pv proof-status --binding <file>` | adds binding coverage |

## Check the tools
Know what each command takes.

| Command | What it does |
|---|---|
| `pv --help` | lists all commands |
| `pv kani --help` | flags for one command |
| `cargo kani --help` | Kani usage |
| `cargo --version` | prints the Cargo version |

## Sources
1. Commands ran on pv 0.75.4 and cargo 1.100.0, 2026-12-04: `pv <command> --help`, `pv proof-status`, `cargo kani --help` and `cargo --version` were run.
2. Course: [Design by Provable Contracts](https://www.coursera.org/learn/dbc?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-dbc-recap), Lesson 1.1, the proof-ladder table.
3. Docs: [Kani](https://model-checking.github.io/kani/), for `cargo kani`.
4. Docs: [Cargo build](https://doc.rust-lang.org/cargo/commands/cargo-build.html) and [Cargo test](https://doc.rust-lang.org/cargo/commands/cargo-test.html).

## From the course
Go deeper in [Design by Provable Contracts on Coursera](https://www.coursera.org/learn/dbc?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-dbc-recap).
More from Pragmatic AI Labs: [newsletter](https://ds500.paiml.com/mailing?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-dbc-recap).
