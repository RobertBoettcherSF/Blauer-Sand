# Blauer-Sand

![Three people on loungers formed from blue sand at the rim of a canyon, looking at the stars](docs/images/blauer-sand-leitmotif.jpg)

An **Ada SPARK** simulation of programmable matter made of grain-sized blue nanites that respond to human will.

Three people walk up to the rim of a canyon at night and decide to sit down. Beneath them lies a small patch of blue sand. By their intention, the grains rise smoothly into three pool-style loungers — two together on the left and one on the right — while they sit back and watch the stars. Because the nanites follow whatever people intend to manifest, the loungers are only the opening scene: any participant can intend a lounger, bench, table, shelter, wall, or flatten the sand again at any spot on the patch.

---

## Try It in the Browser

The browser demo (`docs/index.html`) runs the **compiled Ada SPARK kernel in WebAssembly** directly in your browser — no server or install required. You can watch the leitmotif scene form, dissolve it back into flat blue sand, or pick any shape and click the sand patch to manifest it yourself.

- **Browser demo** (commit-pinned link to the published build): [https://rawcdn.githack.com/RobertBoettcherSF/Blauer-Sand/c999294474763a70a960ebc946b2a8cd3a238666/docs/index.html](https://rawcdn.githack.com/RobertBoettcherSF/Blauer-Sand/c999294474763a70a960ebc946b2a8cd3a238666/docs/index.html)
- **Local preview**: open `docs/index.html` directly in a modern browser.

---

## Design & Architecture

- **Human will as commands**: every intention (manifest a shape at a place and orientation, dissolve, move, or configure a slot) enters through a single deterministic `Apply_Command` path.
- **Strict grain conservation**: every simulation step moves discrete grains from surplus cells to deficit cells while conserving total sand mass.
- **Multiplayer & save-ready from day one**: 1 to 6 interchangeable Human or AI player slots, simulation state separated from rendering and input, and a deterministic, versioned 2049-byte binary state serializer with checksum verification.
- **Formal contracts**: SPARK contracts in `kern/*.ads` tagged with `--  INV: Name` and cross-checked bidirectionally against `docs/kern-vertraege.md`.
- **Native & WebAssembly equivalence**: the same plain-Ada kernel compiles natively (0 warnings on GNAT 12.3 and GNAT 14) and to WebAssembly, with automated bit-exact state-hash verification.

---

## Project Structure

- `kern/`: SPARK-annotated Ada simulation kernel (`bs_types`, `bs_shapes`, `bs_sim`, `bs_codec`).
- `host/`: integer-only C/WebAssembly host ABI (`bs_host`) and minimal WASM runtime handler (`host/wasm/`).
- `tests/`: plain-Ada test suites (`test_kern`, bidirectional contract check `test_inv_docs`, and native ABI smoke test `test_host_smoke`).
- `docs/`: leitmotif artwork (`docs/images/`), kernel contract catalogue (`docs/kern-vertraege.md`), glossary (`docs/GLOSSARY.md`), version stamp (`docs/version.txt`), and self-contained browser demo (`docs/index.html`).
- `web/`: browser demo HTML template (`web/template.html`).
- `tools/`: WebAssembly build and native-vs-WASM hash verification scripts (`build_wasm.sh`, `wasm_check.mjs`).
- `blauer_sand.gpr`: GNAT project file for SPARK / GNATprove analysis.
- `run-tests.sh`: single test entry point.
- `CONTRIBUTING.md`: contribution guidelines.

---

## Getting Started

### Prerequisites

- GNAT Ada compiler (tested with GNAT 12.3 and GNAT 14)
- Git
- *(Optional, for rebuilding WebAssembly)* AdaWebPack (`llvm-gcc --target=wasm32`), `wasm-ld`, and Node.js

### Setup & Running Tests

1. Clone the repository:
   ```bash
   git clone https://github.com/RobertBoettcherSF/Blauer-Sand.git
   cd Blauer-Sand
   ```
2. Run the full test suite:
   ```bash
   ./run-tests.sh
   ```
   To test with a specific compiler:
   ```bash
   GNATMAKE=gnatmake-14 ./run-tests.sh
   ```
   Each suite prints one summary line, ending with `smoke ok`. The exit code is the verdict.

---

## License

MIT License — see [LICENSE](LICENSE).
