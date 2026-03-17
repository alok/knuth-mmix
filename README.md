# knuth-mmix

`knuth-mmix` is a Lean 4 package that models a useful executable slice of Donald Knuth's MMIX
architecture as an embedded DSL.

The package is centered around Lean's `BitVec` type:

- `Byte`, `Wyde`, `Tetra`, and `Octa` are direct MMIX word-size aliases.
- registers are addressed by 8-bit register numbers (`$0` through `$255`).
- memory is a sparse big-endian byte store.
- the assembler and evaluator work with fixed-width MMIX encodings instead of ad hoc integers.

## Current scope

This initial package includes:

- a BitVec-based machine state and sparse memory model
- label-aware assembly into real 32-bit MMIX instruction words for an initial subset
- executable semantics for arithmetic, logic, loads/stores, jumps, branches, and `GET`/`PUT`
- a small quasiquoter for assembly fragments
- example checks that compile as part of the library

The executable model deliberately keeps the general register file flat. It does **not** yet model
Knuth's local-register stack discipline (`rL`, `rO`, `rS`, `PUSHJ`, `POP`, traps, etc.).

## Example

```lean
import KnuthMmix

open KnuthMmix

def copyAndCompare : Program := [mmix|
  SETL $0, 0x1234;
  INCML $0, 0x5678;
  SETL $1, 0x0010;
  STOU $0, $1, 0;
  LDOU $2, $1, 0;
  CMPU $3, $0, $2;
  BNZ $3, fail;
  JMP done;
  fail:;
  SETL $4, 1;
  done:;
  SWYM
]

def runCopyAndCompare : Except String Machine := do
  let assembled ← Program.assemble copyAndCompare
  Machine.run 16 assembled {}
```

## Layout

- `KnuthMmix/Word.lean`: MMIX word sizes, lane helpers, big-endian byte packing
- `KnuthMmix/Memory.lean`: sparse aligned memory operations
- `KnuthMmix/Instruction.lean`: instruction AST, label assembly, opcode encoding
- `KnuthMmix/Machine.lean`: executable machine semantics
- `KnuthMmix/Syntax.lean`: `[mmix| ... ]` quasiquoter
- `KnuthMmix/Examples.lean`: build-time examples

## Building

```bash
lake build
```

## Reservoir

The package is configured for Reservoir indexing:

- `lake-manifest.json` is generated at the repo root
- the package declares an OSI-approved SPDX license
- the README and package metadata are in place

Actual inclusion on <https://reservoir.lean-lang.org/> still depends on the repository being pushed
to a public GitHub repo that satisfies Reservoir's current indexing requirements.
