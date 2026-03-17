import KnuthMmix.Syntax

namespace KnuthMmix

def encodeSetl : Except String (Array Tetra) :=
  Program.encode [mmix| SETL $45, 0x5840]

def encodeSetlOk : Bool := match encodeSetl with
    | .ok words => words == #[0xE32D5840#32]
    | .error _ => false

example : encodeSetlOk = true := by
  native_decide

def encodeForwardBranch : Except String (Array Tetra) :=
  Program.encode [mmix| BNZ $1, skip; SWYM; skip:; SWYM]

def encodeForwardBranchOk : Bool := match encodeForwardBranch with
    | .ok words => words == #[0x4A010002#32, 0xFD000000#32, 0xFD000000#32]
    | .error _ => false

example : encodeForwardBranchOk = true := by
  native_decide

def literalRoundTrip : Except String Octa := do
  let assembled ← Program.assemble (Program.materialize (regLit 7) 0x123456789ABCDEF0#64)
  let machine ← Machine.run 8 assembled {}
  pure <| machine.readReg (regLit 7)

def literalRoundTripOk : Bool := match literalRoundTrip with
    | .ok value => value == 0x123456789ABCDEF0#64
    | .error _ => false

example : literalRoundTripOk = true := by
  native_decide

def memoryRoundTripProgram : Program := [mmix|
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

def memoryRoundTrip : Except String (Octa × Octa) := do
  let assembled ← Program.assemble memoryRoundTripProgram
  let machine ← Machine.run 16 assembled {}
  pure (machine.readReg (regLit 2), machine.readReg (regLit 4))

def memoryRoundTripOk : Bool := match memoryRoundTrip with
    | .ok value => value == (0x0000000056781234#64, 0x0000000000000000#64)
    | .error _ => false

example : memoryRoundTripOk = true := by
  native_decide

end KnuthMmix
