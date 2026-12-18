# Contributing to Blauer-Sand

Thank you for your interest in **Blauer-Sand**.

## Core Rules
- **Original work only**: never copy names, graphics, text, audio, or data tables from third-party sources.
- **Language**: write all code, comments, documentation, and commit messages in English.
- **License**: contributions are under the repository's MIT License (`LICENSE`).
- **Simple first**: keep the Ada SPARK kernel (`kern/`) small, deterministic, heap-free, and free of OS dependencies so the same code runs natively and in WebAssembly.
- **Zero warnings**: all Ada code must compile with zero warnings under `-gnat2022 -gnata -gnatwa -gnatwe` on both GNAT 12.3 and GNAT 14. Do not suppress warnings or add silent clamps.
- **SPARK contracts**: every contract in `kern/*.ads` carries a `--  INV: Name` comment and a matching `### INV: Name` entry in `docs/kern-vertraege.md`.
- **Bug fixes**: commit a failing test first, then commit the fix.
- **No line-number links**: avoid `#L` line anchors in documentation.

## Running Tests
From the repository root:

```bash
./run-tests.sh
```

Every suite prints one summary line, ending with `smoke ok`. The process exit code is the verdict.
