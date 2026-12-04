# Design by Provable Contracts start: check the tools first

![Design by Provable Contracts start cheat sheet from Pragmatic AI Labs: four steps check, build, test, status, with tool checks, two starting proof rungs and the status card.](dbc-start-cheat-sheet.png)

Confirm pv runs, build and test, then read the status of your contracts.
Download: [PDF](dbc-start-cheat-sheet.pdf) · [PNG](dbc-start-cheat-sheet.png)

## Check the tools
| Command | What it does |
|---|---|
| `pv --version` | prints the pv version |
| `pv --help` | lists the pv commands |
| `cargo --version` | prints the Cargo version |

## Two rungs to start
L1 compiles. L3 tests sampled inputs.

| Command | What it does |
|---|---|
| `cargo build` | L1: types align, code compiles |
| `cargo test` | L3: invariant holds on sampled inputs |
| `pv proof-status contracts` | L1 to L5 status on one card |

## Read the status card
One report per run, as text or JSON.

| Column or command | What it does |
|---|---|
| `Level` | the highest rung the contract reaches |
| `Tests` | tests counted for the contract |
| `pv proof-status --format json` | the same report as JSON |

## Sources
1. Commands ran on pv 0.75.4 and cargo 1.100.0, 2026-12-04: `pv --version`, `pv --help`, `pv proof-status contracts`, `pv proof-status --help` and `cargo --version` were run; the status card columns are from that run's output.
2. Course: [Design by Provable Contracts](https://www.coursera.org/learn/dbc?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-dbc-start), Lesson 1.1, the proof-ladder table.
3. Docs: [Cargo build](https://doc.rust-lang.org/cargo/commands/cargo-build.html) and [Cargo test](https://doc.rust-lang.org/cargo/commands/cargo-test.html).

## From the course
Go deeper in [Design by Provable Contracts on Coursera](https://www.coursera.org/learn/dbc?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-dbc-start).
More from Pragmatic AI Labs: [newsletter](https://ds500.paiml.com/mailing?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-dbc-start).
