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

def encodeNonFloatSurface : Except String (Array Tetra) :=
  Program.encode [mmix|
    MULU $2, $3, 4;
    MOR $1, $2, $3;
    STCO 0x7F, $4, 8;
    TRIP 1, 10, 11
  ]

def encodeNonFloatSurfaceOk : Bool := match encodeNonFloatSurface with
    | .ok words => words == #[0x1B020304#32, 0xDC010203#32, 0xB57F0408#32, 0xFF010A0B#32]
    | .error _ => false

example : encodeNonFloatSurfaceOk = true := by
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

def mulDivRoundTrip : Except String (Octa × Octa × Octa × Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SETL $0, 9;
    SETL $1, 5;
    MUL $2, $0, $1;
    MULU $3, $0, $1;
    GET $4, rH;
    DIV $5, $2, 7;
    GET $6, rR;
    PUT rD, 0;
    DIVU $7, $2, 4;
    GET $8, rR;
    SWYM
  ]
  let machine ← Machine.run 20 assembled {}
  pure
    ( machine.readReg (regLit 2)
    , machine.readReg (regLit 3)
    , machine.readReg (regLit 4)
    , machine.readReg (regLit 5)
    , machine.readReg (regLit 6)
    , machine.readReg (regLit 7)
    , machine.readReg (regLit 8)
    )

def mulDivRoundTripOk : Bool := match mulDivRoundTrip with
    | .ok value => value == (45#64, 45#64, 0#64, 6#64, 3#64, 11#64, 1#64)
    | .error _ => false

example : mulDivRoundTripOk = true := by
  native_decide

def byteMatrixRoundTrip : Except String (Octa × Octa × Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SET $0, 0x8040201008040201;
    SET $1, 0x0123456789ABCDEF;
    MOR $2, $0, $1;
    MXOR $3, $0, $1;
    SET $4, 0x1111222233334444;
    SET $5, 0xAAAABBBBCCCCDDDD;
    SET $9, 0x00FF00FF00FF00FF;
    PUT rM, $9;
    MUX $6, $4, $5;
    SETL $13, 0x00FF;
    SETL $14, 0x000F;
    SADD $7, $13, $14;
    SET $10, 0x123456789ABCDEF0;
    BDIF $11, $10, 0x0F;
    WDIF $12, $10, $10;
    SWYM
  ]
  let machine ← Machine.run 40 assembled {}
  pure
    ( machine.readReg (regLit 2)
    , machine.readReg (regLit 3)
    , machine.readReg (regLit 6)
    , machine.readReg (regLit 7)
    , machine.readReg (regLit 11)
    , machine.readReg (regLit 12)
    )

def byteMatrixRoundTripOk : Bool := match byteMatrixRoundTrip with
    | .ok value =>
        value ==
          ( 0x0123456789ABCDEF#64
          , 0x0123456789ABCDEF#64
          , 0xAA11BB22CC33DD44#64
          , 4#64
          , 0x123456789ABCDEE1#64
          , 0#64
          )
    | .error _ => false

example : byteMatrixRoundTripOk = true := by
  native_decide

def memorySystemRoundTrip : Except String (Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SET $0, 0x1122334455667788;
    SETL $1, 0x0040;
    STHT $0, $1, 0;
    LDHT $2, $1, 0;
    STCO 0x7F, $1, 8;
    LDUNC $3, $1, 8;
    SETL $9, 0x007F;
    PUT rP, $9;
    SETL $4, 9;
    CSWAP $4, $1, 8;
    LDUNC $5, $1, 8;
    PRELD 16, $1, 0;
    PREST 16, $1, 0;
    PREGO 16, $1, 0;
    SYNCD 16, $1, 0;
    SYNCID 16, $1, 0;
    LDVTS $6, $1, 0;
    SYNC 2;
    SWYM
  ]
  let machine ← Machine.run 40 assembled {}
  pure
    ( machine.readReg (regLit 2)
    , machine.readReg (regLit 3)
    , machine.readReg (regLit 4)
    , machine.readReg (regLit 5)
    )

def memorySystemRoundTripOk : Bool := match memorySystemRoundTrip with
    | .ok value => value == (0x1122334400000000#64, 0x7F#64, 1#64, 9#64)
    | .error _ => false

example : memorySystemRoundTripOk = true := by
  native_decide

def tripRoundTrip : Except String (Octa × Octa × Octa × Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix| TRIP 1, 10, 11 ]
  let machine :=
    (((( {} : Machine).writeReg (regLit 10) 0xAA).writeReg (regLit 11) 0xBB).writeSpecial .rJ 0x1234)
  let machine ← Machine.step assembled machine
  pure
    ( machine.readReg (regLit 255)
    , machine.readSpecial .rB
    , machine.readSpecial .rW
    , machine.readSpecial .rX
    , machine.readSpecial .rY
    , machine.readSpecial .rZ
    , machine.pc
    )

def tripRoundTripOk : Bool := match tripRoundTrip with
    | .ok value =>
        value ==
          ( 0x1234#64
          , 0#64
          , 4#64
          , 0x80000000FF010A0B#64
          , 0xAA#64
          , 0xBB#64
          , 0#64
          )
    | .error _ => false

example : tripRoundTripOk = true := by
  native_decide

def trapRoundTrip : Except String (Octa × Octa × Octa × Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix| TRAP 1, 10, 11 ]
  let machine :=
    ((((( {} : Machine).writeReg (regLit 10) 0xAA).writeReg (regLit 11) 0xBB).writeSpecial .rJ 0x1234).writeSpecial .rT 0x40)
  let machine ← Machine.step assembled machine
  pure
    ( machine.readReg (regLit 255)
    , machine.readSpecial .rBB
    , machine.readSpecial .rWW
    , machine.readSpecial .rXX
    , machine.readSpecial .rYY
    , machine.readSpecial .rZZ
    , machine.pc
    )

def trapRoundTripOk : Bool := match trapRoundTrip with
    | .ok value =>
        value ==
          ( 0x1234#64
          , 0#64
          , 4#64
          , 0x8000000000010A0B#64
          , 0xAA#64
          , 0xBB#64
          , 0x40#64
          )
    | .error _ => false

example : trapRoundTripOk = true := by
  native_decide

def floatRoundTrip : Except String
    (Octa × Octa × Octa × Octa × Octa × Octa × Octa × Octa × Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SET $0, 0x3FF8000000000000;
    SET $1, 0x4000000000000000;
    SET $2, 0x4014000000000000;
    SET $3, 0x400A000000000000;
    SET $4, 0x7FF8000000000000;
    SETL $20, 0x0080;
    FADD $5, $0, $1;
    FDIV $6, $2, $1;
    FREM $7, $2, $1;
    FSQRT $8, $0;
    FINT $9, $3;
    FLOT $10, 42;
    FIX $11, $10;
    FIXU $12, $10;
    STSF $0, $20, 0;
    LDSF $13, $20, 0;
    PUT rE, 0;
    FCMP $14, $0, $1;
    FEQL $15, $0, $0;
    FUN $16, $4, $0;
    FCMPE $17, $0, $0;
    FEQLE $18, $0, $0;
    FUNE $19, $4, $0;
    SWYM
  ]
  let machine ← Machine.run 64 assembled {}
  pure
    ( machine.readReg (regLit 5)
    , machine.readReg (regLit 6)
    , machine.readReg (regLit 7)
    , machine.readReg (regLit 8)
    , machine.readReg (regLit 9)
    , machine.readReg (regLit 10)
    , machine.readReg (regLit 11)
    , machine.readReg (regLit 12)
    , machine.readReg (regLit 13)
    , machine.readReg (regLit 14)
    , machine.readReg (regLit 15)
    , machine.readReg (regLit 19)
    )

def floatRoundTripOk : Bool := match floatRoundTrip with
    | .ok value =>
        value ==
          ( 0x400C000000000000#64
          , 0x4004000000000000#64
          , 0xBFF0000000000000#64
          , 0x3FF3988E1409212E#64
          , 0x4008000000000000#64
          , 0x4045000000000000#64
          , 42#64
          , 42#64
          , 0x3FF8000000000000#64
          , (-1#64)
          , 1#64
          , 1#64
          )
    | .error _ => false

example : floatRoundTripOk = true := by
  native_decide

def saveUnsaveRoundTrip : Except String (Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SETL $0, 5;
    SETL $40, 9;
    SAVE $50, 0;
    SETL $0, 1;
    SETL $40, 2;
    UNSAVE $50;
    SWYM
  ]
  let machine ← Machine.run 24 assembled {}
  pure
    ( machine.readReg (regLit 0)
    , machine.readReg (regLit 40)
    , machine.readReg (regLit 50)
    )

def saveUnsaveRoundTripOk : Bool := match saveUnsaveRoundTrip with
    | .ok value => value == (5#64, 9#64, 0#64)
    | .error _ => false

example : saveUnsaveRoundTripOk = true := by
  native_decide

def roundingStatusRoundTrip : Except String (Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SET $0, 0x400E000000000000;
    SET $3, 0x30000;
    PUT rA, $3;
    FIX $1, $0;
    GET $2, rA;
    SWYM
  ]
  let machine ← Machine.run 24 assembled {}
  pure (machine.readReg (regLit 1), machine.readReg (regLit 2))

def roundingStatusRoundTripOk : Bool := match roundingStatusRoundTrip with
    | .ok value => value == (3#64, 0x30001#64)
    | .error _ => false

example : roundingStatusRoundTripOk = true := by
  native_decide

def enabledDivideCheckTrip : Except String (Octa × Octa × Octa × Octa × Octa) := do
  let assembled ← Program.assemble [mmix|
    SETL $0, 10;
    SET $3, 0x8000;
    PUT rA, $3;
    DIV $1, $0, 0;
    SWYM
  ]
  let machine ← Machine.run 6 assembled {}
  let machine ← Machine.step assembled machine
  pure
    ( machine.pc
    , machine.readSpecial .rW
    , machine.readSpecial .rX
    , machine.readSpecial .rY
    , machine.readSpecial .rZ
    )

def enabledDivideCheckTripOk : Bool := match enabledDivideCheckTrip with
    | .ok value =>
        value ==
          ( 16#64
          , 28#64
          , 0x800000001D010000#64
          , 10#64
          , 0#64
          )
    | .error _ => false

example : enabledDivideCheckTripOk = true := by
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
