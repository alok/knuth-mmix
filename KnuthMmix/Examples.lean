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

def encodeExtendedBranches : Except String (Array Tetra) :=
  Program.encode [mmix|
    BN $1, neg;
    PBEV $2, even;
    neg:;
    SWYM;
    even:;
    SWYM
  ]

def encodeExtendedBranchesOk : Bool := match encodeExtendedBranches with
    | .ok words => words == #[0x40010002#32, 0x5E020002#32, 0xFD000000#32, 0xFD000000#32]
    | .error _ => false

example : encodeExtendedBranchesOk = true := by
  native_decide

def encodeExtendedIntegerSurface : Except String (Array Tetra) :=
  Program.encode [mmix|
    GETA $4, target;
    CSN $2, $1, 42;
    ADDU4 $5, $4, 3;
    GO $6, $4, 0;
    target:;
    SWYM
  ]

def encodeExtendedIntegerSurfaceOk : Bool := match encodeExtendedIntegerSurface with
    | .ok words =>
        words == #[0xF4040004#32, 0x6102012A#32, 0x2B050403#32, 0x9F060400#32, 0xFD000000#32]
    | .error _ => false

example : encodeExtendedIntegerSurfaceOk = true := by
  native_decide

def encodeRegisterStackSurface : Except String (Array Tetra) :=
  Program.encode [mmix|
    PUSHJ $1, callee;
    GETA $40, callee;
    PUSHGO $1, $40, 0;
    callee:;
    POP 1, 0
  ]

def encodeRegisterStackSurfaceOk : Bool := match encodeRegisterStackSurface with
    | .ok words =>
        words == #[0xF2010003#32, 0xF4280002#32, 0xBF012800#32, 0xF8010000#32]
    | .error _ => false

example : encodeRegisterStackSurfaceOk = true := by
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

def setPseudoRoundTrip : Except String Octa := do
  let assembled ← Program.assemble [mmix| SET $7, 0x123456789ABCDEF0; SWYM]
  let machine ← Machine.run 8 assembled {}
  pure <| machine.readReg (regLit 7)

def setPseudoRoundTripOk : Bool := match setPseudoRoundTrip with
    | .ok value => value == 0x123456789ABCDEF0#64
    | .error _ => false

example : setPseudoRoundTripOk = true := by
  native_decide

def specialRegisterRoundTrip : Except String Octa := do
  let assembled ← Program.assemble [mmix| PUT rQ, 0x7F; GET $5, rQ; SWYM]
  let machine ← Machine.run 8 assembled {}
  pure <| machine.readReg (regLit 5)

def specialRegisterRoundTripOk : Bool := match specialRegisterRoundTrip with
    | .ok value => value == 0x7F#64
    | .error _ => false

example : specialRegisterRoundTripOk = true := by
  native_decide

def wydePatchRoundTrip : Except String Octa := do
  let assembled ← Program.assemble [mmix|
    SET $0, 0x1234000011112222;
    ORMH $0, 0x00FF;
    ANDNML $0, 0x1111;
    SWYM
  ]
  let machine ← Machine.run 8 assembled {}
  pure <| machine.readReg (regLit 0)

def wydePatchRoundTripOk : Bool := match wydePatchRoundTrip with
    | .ok value => value == 0x123400FF00002222#64
    | .error _ => false

example : wydePatchRoundTripOk = true := by
  native_decide

def integerOpsRoundTrip : Except String (Octa × Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SETL $1, 7;
    ADDU4 $2, $1, 3;
    NEG $3, 20, $2;
    SR $4, $3, 2;
    ANDN $5, $2, 0x0F;
    NXOR $6, $5, 0xF0;
    SWYM
  ]
  let machine ← Machine.run 12 assembled {}
  pure
    ( machine.readReg (regLit 2)
    , machine.readReg (regLit 3)
    , machine.readReg (regLit 4)
    , machine.readReg (regLit 5)
    , machine.readReg (regLit 6)
    )

def integerOpsRoundTripOk : Bool := match integerOpsRoundTrip with
    | .ok value =>
        value =
          ( 31#64
          , 0xFFFFFFFFFFFFFFF5#64
          , 0xFFFFFFFFFFFFFFFD#64
          , 16#64
          , 0xFFFFFFFFFFFFFF1F#64
          )
    | .error _ => false

example : integerOpsRoundTripOk = true := by
  native_decide

def controlFlowRoundTrip : Except String (Octa × Octa × Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SETL $0, 5;
    SUB $1, $0, 9;
    CSN $2, $1, 42;
    ZSP $3, $1, 77;
    GETA $4, target;
    GO $5, $4, 0;
    fail:;
    SETL $6, 1;
    target:;
    LDA $7, $4, 8;
    SWYM
  ]
  let machine ← Machine.run 16 assembled {}
  pure
    ( machine.readReg (regLit 1)
    , machine.readReg (regLit 2)
    , machine.readReg (regLit 3)
    , machine.readReg (regLit 4)
    , machine.readReg (regLit 5)
    , machine.readReg (regLit 7)
    )

def controlFlowRoundTripOk : Bool := match controlFlowRoundTrip with
    | .ok value => value == (-4#64, 42#64, 0#64, 28#64, 24#64, 36#64)
    | .error _ => false

example : controlFlowRoundTripOk = true := by
  native_decide

def pushjPopRoundTrip : Except String (Octa × Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SETL $0, 10;
    SETL $1, 20;
    PUSHJ $1, callee;
    GET $40, rL;
    GET $41, rO;
    GET $42, rS;
    JMP done;
    callee:;
    SETL $0, 7;
    POP 1, 0;
    done:;
    SWYM
  ]
  let machine ← Machine.run 24 assembled {}
  pure
    ( machine.readReg (regLit 0)
    , machine.readReg (regLit 1)
    , machine.readReg (regLit 40)
    , machine.readReg (regLit 41)
    , machine.readReg (regLit 42)
    )

def pushjPopRoundTripOk : Bool := match pushjPopRoundTrip with
    | .ok value => value == (10#64, 7#64, 2#64, 0#64, 0#64)
    | .error _ => false

example : pushjPopRoundTripOk = true := by
  native_decide

def pushgoRoundTrip : Except String (Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SETL $0, 3;
    GETA $40, callee;
    PUSHGO $1, $40, 0;
    GET $41, rL;
    JMP done;
    callee:;
    ADDU $0, $0, 9;
    POP 1, 0;
    done:;
    SWYM
  ]
  let machine ← Machine.run 24 assembled {}
  pure
    ( machine.readReg (regLit 0)
    , machine.readReg (regLit 1)
    , machine.readReg (regLit 41)
    )

def pushgoRoundTripOk : Bool := match pushgoRoundTrip with
    | .ok value => value == (3#64, 9#64, 2#64)
    | .error _ => false

example : pushgoRoundTripOk = true := by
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
