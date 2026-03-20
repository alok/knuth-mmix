import KnuthMmix.Instruction

namespace KnuthMmix

structure SavedContext where
  locals : Array Octa
  globals : Array Octa
  registerStack : Array Octa
  special : Array Octa
  globalThreshold : Nat
  memory : Memory
  pc : Address
  halted : Bool

inductive ExceptionBit
  | d
  | v
  | w
  | i
  | o
  | u
  | z
  | x
  deriving BEq, DecidableEq

inductive RoundMode
  | near
  | off
  | up
  | down

/-- A compact executable MMIX model with local/global register semantics and a hidden register
stack. It still omits larger subsystems such as trips, traps, floating point, and the full
operating environment. -/
structure Machine where
  locals : Array Octa := #[]
  globals : Register → Octa := fun _ => 0
  registerStack : Array Octa := #[]
  special : SpecialRegister → Octa := fun _ => 0
  globalThreshold : Nat := 32
  savedContexts : Std.HashMap Nat SavedContext := {}
  nextContextId : Nat := 1
  memory : Memory := {}
  pc : Address := 0
  halted : Bool := false

namespace BranchCondition

def holds : BranchCondition → Octa → Bool
  | .negative, value => value.toInt < 0
  | .zero, value => value.toInt = 0
  | .positive, value => value.toInt > 0
  | .odd, value => value.toNat % 2 = 1
  | .nonnegative, value => value.toInt ≥ 0
  | .nonzero, value => value.toInt ≠ 0
  | .nonpositive, value => value.toInt ≤ 0
  | .even, value => value.toNat % 2 = 0

end BranchCondition

namespace Machine

private def exceptionOrder : List ExceptionBit :=
  [.d, .v, .w, .i, .o, .u, .z, .x]

private def eventBitPos : ExceptionBit → Nat
  | .d => 7
  | .v => 6
  | .w => 5
  | .i => 4
  | .o => 3
  | .u => 2
  | .z => 1
  | .x => 0

private def eventMask (bit : ExceptionBit) : Nat := 2 ^ eventBitPos bit
private def enableMask (bit : ExceptionBit) : Nat := 2 ^ (eventBitPos bit + 8)

private def handlerPc (bit : ExceptionBit) : Address :=
  octaLit <|
    match bit with
    | .d => 16
    | .v => 32
    | .w => 48
    | .i => 64
    | .o => 80
    | .u => 96
    | .z => 112
    | .x => 128

private def setGlobal (globals : Register → Octa) (register : Register) (value : Octa) :
    Register → Octa :=
  fun r => if r = register then value else globals r

private def indexedValues (f : Nat → Octa) : Array Octa :=
  (List.range 256).map f |>.toArray

private def stackCursor (machine : Machine) : Octa :=
  octaLit (8 * machine.registerStack.size)

private def extendLocals (machine : Machine) (count : Nat) : Machine :=
  if count ≤ machine.locals.size then
    machine
  else
    { machine with locals := machine.locals ++ Array.replicate (count - machine.locals.size) 0 }

private def setLocalAt (machine : Machine) (index : Nat) (value : Octa) : Machine :=
  if _h : index < machine.locals.size then
    { machine with locals := machine.locals.set! index value }
  else
    machine

private def setLocalCount (machine : Machine) (count : Nat) : Machine :=
  if count ≤ machine.locals.size then
    { machine with locals := machine.locals.extract 0 count }
  else
    { machine with locals := machine.locals ++ Array.replicate (count - machine.locals.size) 0 }

def readReg (machine : Machine) (register : Register) : Octa :=
  let index := register.toNat
  if h : index < machine.locals.size then
    machine.locals[index]
  else if index ≥ machine.globalThreshold then
    machine.globals register
  else
    0

def writeReg (machine : Machine) (register : Register) (value : Octa) : Machine :=
  let index := register.toNat
  if index < machine.locals.size then
    machine.setLocalAt index value
  else if index ≥ machine.globalThreshold then
    { machine with globals := setGlobal machine.globals register value }
  else
    let machine := machine.extendLocals (index + 1)
    machine.setLocalAt index value

def readSpecial (machine : Machine) (register : SpecialRegister) : Octa :=
  match register with
  | .rL => octaLit machine.locals.size
  | .rG => octaLit machine.globalThreshold
  | .rO => machine.stackCursor
  | .rS => machine.stackCursor
  | _ => machine.special register

def writeSpecial (machine : Machine) (register : SpecialRegister) (value : Octa) : Machine :=
  match register with
  | .rL =>
      let count := min value.toNat machine.globalThreshold
      machine.setLocalCount count
  | .rG =>
      let threshold := min 255 <| max 32 <| max machine.locals.size value.toNat
      { machine with globalThreshold := threshold }
  | .rA =>
      { machine with special := fun r => if r = register then octaLit (value.toNat % (2 ^ 18)) else machine.special r }
  | .rO | .rS =>
      machine
  | _ =>
      { machine with special := fun r => if r = register then value else machine.special r }

private def currentRoundMode (machine : Machine) : RoundMode :=
  match ((machine.readSpecial .rA).toNat >>> 16) % 4 with
  | 1 => .off
  | 2 => .up
  | 3 => .down
  | _ => .near

private def roundFloat (mode : RoundMode) (value : Float) : Float :=
  match mode with
  | .near => value.round
  | .off => if value < 0 then value.ceil else value.floor
  | .up => value.ceil
  | .down => value.floor

private def snapshotSpecials (machine : Machine) : Array Octa :=
  ((List.range 32).map (fun i => machine.readSpecial (match i with
    | 0 => .rB | 1 => .rD | 2 => .rE | 3 => .rH | 4 => .rJ | 5 => .rM | 6 => .rR | 7 => .rBB
    | 8 => .rC | 9 => .rN | 10 => .rO | 11 => .rS | 12 => .rI | 13 => .rT | 14 => .rTT | 15 => .rK
    | 16 => .rQ | 17 => .rU | 18 => .rV | 19 => .rG | 20 => .rL | 21 => .rA | 22 => .rF | 23 => .rP
    | 24 => .rW | 25 => .rX | 26 => .rY | 27 => .rZ | 28 => .rWW | 29 => .rXX | 30 => .rYY | _ => .rZZ))).toArray

private def specialAt! (values : Array Octa) (register : SpecialRegister) : Octa :=
  values.getD register.code.toNat 0

private def snapshot (machine : Machine) : SavedContext :=
  { locals := machine.locals
  , globals := indexedValues (fun i => machine.globals (regLit i))
  , registerStack := machine.registerStack
  , special := snapshotSpecials machine
  , globalThreshold := machine.globalThreshold
  , memory := machine.memory
  , pc := machine.pc
  , halted := machine.halted
  }

private def restore (machine : Machine) (context : SavedContext) : Machine :=
  { machine with
      locals := context.locals
      globals := fun r => context.globals.getD r.toNat 0
      registerStack := context.registerStack
      special := fun r => specialAt! context.special r
      globalThreshold := context.globalThreshold
      memory := context.memory
      pc := context.pc
      halted := context.halted
  }

private def saveContext (machine : Machine) (dst : Register) : Machine :=
  let token := machine.nextContextId
  let context := machine.snapshot
  let machine :=
    { machine with savedContexts := machine.savedContexts.insert token context, nextContextId := token + 1 }
  let machine := machine.writeReg dst (octaLit token)
  machine.writeSpecial .rL 0

private def unsaveContext (machine : Machine) (src : Register) : Except String Machine := do
  let token := (machine.readReg src).toNat
  let context ←
    match machine.savedContexts.get? token with
    | some context => pure context
    | none => throw s!"unknown saved MMIX context token {token}"
  let machine := machine.restore context
  pure { machine with savedContexts := machine.savedContexts.erase token }

private def recordEvents (machine : Machine) (bits : List ExceptionBit) : Machine :=
  let ra := (machine.readSpecial .rA).toNat
  let ra := bits.foldl (fun acc bit => acc ||| eventMask bit) ra
  machine.writeSpecial .rA (octaLit ra)

private def firstEnabledException? (machine : Machine) (bits : List ExceptionBit) : Option ExceptionBit :=
  exceptionOrder.find? fun bit => bits.contains bit && (((machine.readSpecial .rA).toNat &&& enableMask bit) != 0)

private def trapForArithmetic (program : AssembledProgram) (machine : Machine)
    (instruction : Instruction) (fallthrough y z _result : Octa) (bit : ExceptionBit) :
    Except String Machine := do
  let word ← instruction.encodeAt program.labels machine.pc
  let xWord := (octaLit 0x80000000 <<< 32) ||| zeroExtendTetra word
  let machine := machine.writeSpecial .rB (machine.readReg (regLit 255))
  let machine := machine.writeReg (regLit 255) (machine.readSpecial .rJ)
  let machine := machine.writeSpecial .rW fallthrough
  let machine := machine.writeSpecial .rX xWord
  let machine := machine.writeSpecial .rY y
  let machine := machine.writeSpecial .rZ z
  pure { machine with pc := handlerPc bit }

private def finishArithmetic (program : AssembledProgram) (machine : Machine) (instruction : Instruction)
    (fallthrough : Address) (y z result : Octa) (flags : List ExceptionBit) (write : Machine → Machine) :
    Except String Machine := do
  match machine.firstEnabledException? flags with
  | some bit =>
      trapForArithmetic program machine instruction fallthrough y z result bit
  | none =>
      let machine := write machine
      let machine := machine.recordEvents flags
      pure { machine with pc := fallthrough }

def evalSource (machine : Machine) : Source → Octa
  | .reg register => machine.readReg register
  | .imm value => zeroExtendByte value

def nextPc (machine : Machine) : Address := machine.pc + 4

private def alignedInstructionTarget (addr : Address) : Address :=
  alignDown addr 4

private def buildTrapWord (opcode x y z : Byte) : Octa :=
  (octaLit 0x80000000 <<< 32) ||| fromBigEndianBytes [opcode, x, y, z]

private def octaToFloat (value : Octa) : Float :=
  Float.ofBits (UInt64.ofNat value.toNat)

private def floatToOcta (value : Float) : Octa :=
  BitVec.ofNat 64 value.toBits.toNat

private def tetraToFloat (value : Tetra) : Float :=
  (Float32.ofBits (UInt32.ofNat value.toNat)).toFloat

private def floatToTetra (value : Float) : Tetra :=
  BitVec.ofNat 32 (value.toFloat32.toBits.toNat)

private def floatExponent (value : Float) : Int :=
  let bits := value.toBits.toNat
  let exp := (bits >>> 52) % 0x800
  if exp = 0 then
    -1022
  else
    Int.ofNat exp - 1023

private def epsilonClose (epsilon lhs rhs : Float) : Bool :=
  let scale := max (floatExponent lhs) (floatExponent rhs)
  let bound := epsilon.abs.scaleB scale
  (lhs - rhs).abs ≤ bound

private def popcount64 (value : Octa) : Nat :=
  (List.range 64).foldl
    (fun acc i => acc + (((value.toNat >>> i) % 2)))
    0

private def laneDiff (width : Memory.Width) (lhs rhs : Octa) : Octa :=
  let laneBytes := width.bytes
  let laneBits := 8 * laneBytes
  let laneCount := 8 / laneBytes
  let bytes :=
    ((List.range laneCount).map fun i =>
      let shift := (laneCount - 1 - i) * laneBits
      let modulus := 2 ^ laneBits
      let l := (lhs.toNat >>> shift) % modulus
      let r := (rhs.toNat >>> shift) % modulus
      bigEndianBytes laneBytes (octaLit (if l ≥ r then l - r else 0))).flatten
  fromBigEndianBytes bytes

private def matrixBit (value : Octa) (row col : Nat) : Bool :=
  ((value.toNat >>> ((7 - row) * 8 + (7 - col))) % 2) = 1

private def matrixOp (xorMode : Bool) (lhs rhs : Octa) : Octa :=
  (List.range 64).foldl
    (fun acc idx =>
      let row := idx / 8
      let col := idx % 8
      let bit :=
        (List.range 8).foldl
          (fun cur k =>
            let term := matrixBit lhs k col && matrixBit rhs row k
            if xorMode then xor cur term else cur || term)
          false
      if bit then
        acc ||| ((1 : Octa) <<< ((7 - row) * 8 + (7 - col)))
      else
        acc)
    0

private def localPushCount (machine : Machine) (register : Register) : Nat × Machine :=
  let x := register.toNat
  if x < machine.globalThreshold then
    let machine := machine.extendLocals (x + 1)
    (x, machine)
  else
    (machine.locals.size, machine)

private def pushFrame (machine : Machine) (count : Nat) : Machine :=
  let saved := machine.locals.extract 0 count
  let stack := machine.registerStack ++ saved ++ #[octaLit count]
  let locals :=
    if count + 1 ≤ machine.locals.size then
      machine.locals.extract (count + 1) machine.locals.size
    else
      #[]
  { machine with registerStack := stack, locals }

private def popFrame (machine : Machine) (requestedReturns : Nat) (offsetWords : Int) :
    Except String Machine := do
  let returnCount := min requestedReturns (machine.locals.size + 1)
  let xWord ←
    match machine.registerStack.back? with
    | some value => pure value
    | none => throw "POP with empty register stack"
  let callerLocals := xWord.toNat % 256
  if machine.registerStack.size < callerLocals + 1 then
    throw "register stack underflow during POP"
  let prefixSize := machine.registerStack.size - (callerLocals + 1)
  let saved := machine.registerStack.extract prefixSize (prefixSize + callerLocals)
  let stack := machine.registerStack.extract 0 prefixSize
  let mainReturn :=
    if returnCount = 0 then 0 else machine.readReg (regLit (returnCount - 1))
  let tailReturns :=
    ((List.range (returnCount - 1)).map fun i => machine.readReg (regLit i)).toArray
  let returns :=
    if returnCount = 0 then #[] else #[mainReturn] ++ tailReturns
  let newLocalCount := min (callerLocals + returnCount) machine.globalThreshold
  let locals := (saved ++ returns).extract 0 newLocalCount
  let returnPc :=
    BitVec.ofInt 64 (Int.ofNat (machine.readSpecial .rJ).toNat + 4 * offsetWords)
  pure { machine with registerStack := stack, locals, pc := returnPc }

private def execMul (unsigned : Bool) (lhs rhs : Octa) : Octa × Option Octa :=
  if unsigned then
    let product := lhs.toNat * rhs.toNat
    (octaLit product, some (octaLit (product >>> 64)))
  else
    (BitVec.ofInt 64 (lhs.toInt * rhs.toInt), none)

private def execDiv (machine : Machine) (unsigned : Bool) (lhs rhs : Octa) : Octa × Octa :=
  if unsigned then
    let d := machine.readSpecial .rD
    if rhs.toNat = 0 || rhs.toNat ≤ d.toNat then
      (d, lhs)
    else
      let dividend := d.toNat * 2 ^ 64 + lhs.toNat
      (octaLit (dividend / rhs.toNat), octaLit (dividend % rhs.toNat))
  else if rhs.toInt = 0 then
    (0, lhs)
  else
    let q := lhs.toInt / rhs.toInt
    let r := lhs.toInt % rhs.toInt
    (BitVec.ofInt 64 q, BitVec.ofInt 64 r)

private def execFloatConvert (op : FloatConvertOp) (src : Octa) : Octa :=
  let value :=
    match op with
    | .flot => Float.ofInt src.toInt
    | .flotu => (UInt64.ofNat src.toNat).toFloat
    | .sflot => (Float.ofInt src.toInt).toFloat32.toFloat
    | .sflotu => ((UInt64.ofNat src.toNat).toFloat).toFloat32.toFloat
  floatToOcta value

private def execFloatUnary (machine : Machine) (op : FloatUnaryOp) (src : Octa) : Octa :=
  let value := octaToFloat src
  match op with
  | .fix => Int64.toBitVec ((roundFloat machine.currentRoundMode value).toInt64)
  | .fixu => BitVec.ofNat 64 (roundFloat machine.currentRoundMode value).toUInt64.toNat
  | .fsqrt => floatToOcta value.sqrt
  | .fint => floatToOcta (roundFloat machine.currentRoundMode value)

private def execFloatBinary (op : FloatBinaryOp) (lhs rhs : Octa) : Octa :=
  let x := octaToFloat lhs
  let y := octaToFloat rhs
  let value :=
    match op with
    | .fadd => x + y
    | .fsub => x - y
    | .fmul => x * y
    | .fdiv => x / y
    | .frem =>
        let n := (x / y).round
        x - n * y
  floatToOcta value

private def execFloatCompare (machine : Machine) (op : FloatCompareOp) (lhs rhs : Octa) : Octa :=
  let x := octaToFloat lhs
  let y := octaToFloat rhs
  let epsilon := octaToFloat (machine.readSpecial .rE)
  let value :=
    match op with
    | .fcmp =>
        if x < y then BitVec.ofInt 64 (-1) else if y < x then 1 else 0
    | .feql =>
        if !x.isNaN && !y.isNaN && x == y then 1 else 0
    | .fun =>
        if x.isNaN || y.isNaN then 1 else 0
    | .fcmpe =>
        if x.isNaN || y.isNaN || epsilon.isNaN then
          0
        else if epsilonClose epsilon x y then
          0
        else if x < y then
          BitVec.ofInt 64 (-1)
        else if y < x then
          1
        else
          0
    | .feqle =>
        if x.isNaN || y.isNaN || epsilon.isNaN then
          0
        else if epsilonClose epsilon x y then 1 else 0
    | .fune =>
        if x.isNaN || y.isNaN || epsilon.isNaN then 1 else 0
  value

private def execBinary (op : BinaryOp) (lhs rhs : Octa) : Octa :=
  match op with
  | .add => lhs + rhs
  | .addu => lhs + rhs
  | .addu2 => (lhs <<< 1) + rhs
  | .addu4 => (lhs <<< 2) + rhs
  | .addu8 => (lhs <<< 3) + rhs
  | .addu16 => (lhs <<< 4) + rhs
  | .sub => lhs - rhs
  | .subu => lhs - rhs
  | .or => lhs ||| rhs
  | .orn => lhs ||| ~~~rhs
  | .nor => ~~~(lhs ||| rhs)
  | .and => lhs &&& rhs
  | .andn => lhs &&& ~~~rhs
  | .nand => ~~~(lhs &&& rhs)
  | .xor => lhs ^^^ rhs
  | .nxor => ~~~(lhs ^^^ rhs)
  | .sl => lhs <<< rhs.toNat
  | .slu => lhs <<< rhs.toNat
  | .sr => lhs.sshiftRight rhs.toNat
  | .sru => lhs >>> rhs.toNat
  | .cmp => signedCompare lhs rhs
  | .cmpu => unsignedCompare lhs rhs

def step (program : AssembledProgram) (machine : Machine) : Except String Machine := do
  if machine.halted then
    pure machine
  else
    match program.fetch? machine.pc with
    | none => pure { machine with halted := true }
    | some instruction =>
        let fallthrough := machine.nextPc
        match instruction with
        | .set dst src =>
            pure { (machine.writeReg dst (machine.readReg src)) with pc := fallthrough }
        | .setWyde lane dst imm =>
            pure { (machine.writeReg dst (WydeLane.inject lane imm)) with pc := fallthrough }
        | .incWyde lane dst imm =>
            let value := machine.readReg dst + WydeLane.inject lane imm
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .orWyde lane dst imm =>
            let value := machine.readReg dst ||| WydeLane.inject lane imm
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .andnWyde lane dst imm =>
            let value := machine.readReg dst &&& ~~~(WydeLane.inject lane imm)
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .binary op dst lhs rhs =>
            let value := execBinary op (machine.readReg lhs) (machine.evalSource rhs)
            let flags :=
              match op with
              | .add =>
                  let s := (machine.readReg lhs).toInt + (machine.evalSource rhs).toInt
                  if s < -(2 ^ 63 : Int) || s ≥ 2 ^ 63 then [.v] else []
              | .sub =>
                  let s := (machine.readReg lhs).toInt - (machine.evalSource rhs).toInt
                  if s < -(2 ^ 63 : Int) || s ≥ 2 ^ 63 then [.v] else []
              | .sl =>
                  let shift := (machine.evalSource rhs).toNat
                  let lhsVal := machine.readReg lhs
                  let result := lhsVal <<< shift
                  if shift > 0 && result.sshiftRight shift != lhsVal then [.v] else []
              | _ => []
            finishArithmetic program machine instruction fallthrough (machine.readReg lhs) (machine.evalSource rhs) value flags (fun m => m.writeReg dst value)
        | .mul unsigned dst lhs rhs =>
            let (value, high?) := execMul unsigned (machine.readReg lhs) (machine.evalSource rhs)
            let flags :=
              if unsigned then [] else
                let p := (machine.readReg lhs).toInt * (machine.evalSource rhs).toInt
                if p < -(2 ^ 63 : Int) || p ≥ 2 ^ 63 then [.v] else []
            finishArithmetic program machine instruction fallthrough (machine.readReg lhs) (machine.evalSource rhs) value flags
              (fun m =>
                let m := m.writeReg dst value
                match high? with
                | some high => m.writeSpecial .rH high
                | none => m)
        | .div unsigned dst lhs rhs =>
            let (quotient, remainder) := execDiv machine unsigned (machine.readReg lhs) (machine.evalSource rhs)
            let flags :=
              if unsigned then [] else if (machine.evalSource rhs).toInt = 0 then [.d] else []
            finishArithmetic program machine instruction fallthrough (machine.readReg lhs) (machine.evalSource rhs) quotient flags
              (fun m =>
                let m := m.writeReg dst quotient
                m.writeSpecial .rR remainder)
        | .floatConvert op dst src =>
            let value := execFloatConvert op (machine.evalSource src)
            let flags :=
              match op with
              | .sflot | .sflotu =>
                  if floatToOcta (octaToFloat value) != value then [.x] else []
              | _ => []
            finishArithmetic program machine instruction fallthrough 0 (machine.evalSource src) value flags (fun m => m.writeReg dst value)
        | .floatUnary op dst src =>
            let value := execFloatUnary machine op (machine.readReg src)
            let source := octaToFloat (machine.readReg src)
            let rounded := roundFloat machine.currentRoundMode source
            let flags :=
              match op with
              | .fix =>
                  let bad := source.isNaN || !source.isFinite
                  let inexact := rounded != source
                  (if bad then [.w] else []) ++ (if inexact then [.x] else [])
              | .fixu =>
                  let bad := source.isNaN || !source.isFinite || source < 0
                  let inexact := rounded != source
                  (if bad then [.w] else []) ++ (if inexact then [.x] else [])
              | .fsqrt =>
                  if source < 0 then [.i] else []
              | .fint =>
                  if rounded != source then [.x] else []
            finishArithmetic program machine instruction fallthrough 0 (machine.readReg src) value flags (fun m => m.writeReg dst value)
        | .floatBinary op dst lhs rhs =>
            let value := execFloatBinary op (machine.readReg lhs) (machine.readReg rhs)
            let x := octaToFloat (machine.readReg lhs)
            let y := octaToFloat (machine.readReg rhs)
            let resultF := octaToFloat value
            let flags :=
              match op with
              | .fdiv =>
                  if y == 0 && !x.isNaN then [.z] else []
              | .frem =>
                  if resultF != 0 then [.x] else []
              | _ => []
            let flags :=
              flags ++
                (if resultF.isNaN && !x.isNaN && !y.isNaN then [.i] else []) ++
                (if !resultF.isFinite && x.isFinite && y.isFinite then [.o, .x] else [])
            finishArithmetic program machine instruction fallthrough (machine.readReg lhs) (machine.readReg rhs) value flags (fun m => m.writeReg dst value)
        | .floatCompare op dst lhs rhs =>
            let value := execFloatCompare machine op (machine.readReg lhs) (machine.readReg rhs)
            let x := octaToFloat (machine.readReg lhs)
            let y := octaToFloat (machine.readReg rhs)
            let flags :=
              match op with
              | .fcmp =>
                  if x.isNaN || y.isNaN then [.i] else []
              | .fcmpe | .feqle | .fune =>
                  if x.isNaN || y.isNaN || (octaToFloat (machine.readSpecial .rE)).isNaN then [.i] else []
              | _ => []
            finishArithmetic program machine instruction fallthrough (machine.readReg lhs) (machine.readReg rhs) value flags (fun m => m.writeReg dst value)
        | .neg _ dst imm rhs =>
            let value := zeroExtendByte imm - machine.evalSource rhs
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .conditionalSet zeroElse cond dst reg src =>
            if cond.holds (machine.readReg reg) then
              pure { (machine.writeReg dst (machine.evalSource src)) with pc := fallthrough }
            else if zeroElse then
              pure { (machine.writeReg dst 0) with pc := fallthrough }
            else
              pure { machine with pc := fallthrough }
        | .byteDiff width dst lhs rhs =>
            let value := laneDiff width (machine.readReg lhs) (machine.evalSource rhs)
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .mux dst lhs rhs =>
            let mask := machine.readSpecial .rM
            let value := (machine.readReg lhs &&& mask) ||| (machine.evalSource rhs &&& ~~~mask)
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .sadd dst lhs rhs =>
            let value := octaLit <| popcount64 (machine.readReg lhs &&& ~~~(machine.evalSource rhs))
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .matrix op dst lhs rhs =>
            let xorMode := match op with | .mor => false | .mxor => true
            let value := matrixOp xorMode (machine.readReg lhs) (machine.evalSource rhs)
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .load signed width dst base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let value :=
              if signed then Memory.readSigned machine.memory width addr
              else Memory.readUnsigned machine.memory width addr
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .store _ width src base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let memory := Memory.writeUnsigned machine.memory width addr (machine.readReg src)
            pure { machine with memory, pc := fallthrough }
        | .loadShortFloat dst base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let raw := Memory.readUnsigned machine.memory .tetra addr
            let tetra : Tetra := BitVec.ofNat 32 raw.toNat
            pure { (machine.writeReg dst (floatToOcta (tetraToFloat tetra))) with pc := fallthrough }
        | .storeShortFloat src base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let tetra := floatToTetra (octaToFloat (machine.readReg src))
            let memory := Memory.writeUnsigned machine.memory .tetra addr (zeroExtendTetra tetra)
            pure { machine with memory, pc := fallthrough }
        | .loadHighTetra dst base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let hi := Memory.readUnsigned machine.memory .tetra addr
            let value := zeroExtendTetra (BitVec.ofNat 32 hi.toNat) <<< 32
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .storeHighTetra src base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let high : Tetra := BitVec.ofNat 32 ((machine.readReg src).toNat >>> 32)
            let memory := Memory.writeUnsigned machine.memory .tetra addr (zeroExtendTetra high)
            pure { machine with memory, pc := fallthrough }
        | .storeConstantOcta constant base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let memory := Memory.writeUnsigned machine.memory .octa addr (zeroExtendByte constant)
            pure { machine with memory, pc := fallthrough }
        | .compareSwap dst base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let current := Memory.readUnsigned machine.memory .octa addr
            if current = machine.readSpecial .rP then
              let memory := Memory.writeUnsigned machine.memory .octa addr (machine.readReg dst)
              pure { (machine.writeReg dst 1) with memory, pc := fallthrough }
            else
              let machine := machine.writeSpecial .rP current
              pure { (machine.writeReg dst 0) with pc := fallthrough }
        | .uncachedLoad dst base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let value := Memory.readUnsigned machine.memory .octa addr
            pure { (machine.writeReg dst value) with pc := fallthrough }
        | .uncachedStore src base offset =>
            let addr := machine.readReg base + machine.evalSource offset
            let memory := Memory.writeUnsigned machine.memory .octa addr (machine.readReg src)
            pure { machine with memory, pc := fallthrough }
        | .hint _ _ _ _ =>
            pure { machine with pc := fallthrough }
        | .get dst src =>
            pure { (machine.writeReg dst (machine.readSpecial src)) with pc := fallthrough }
        | .put dst src =>
            pure { (machine.writeSpecial dst (machine.evalSource src)) with pc := fallthrough }
        | .geta dst target =>
            let addr ← Instruction.resolveTarget program.labels machine.pc target
            pure { (machine.writeReg dst addr) with pc := fallthrough }
        | .jmp target =>
            let pc ←
              Instruction.resolveTarget program.labels machine.pc target
            pure { machine with pc }
        | .go dst base offset =>
            let pc := alignedInstructionTarget (machine.readReg base + machine.evalSource offset)
            pure { (machine.writeReg dst fallthrough) with pc }
        | .pushj dst target =>
            let (count, machine) := localPushCount machine dst
            let machine := machine.pushFrame count
            let pc ← Instruction.resolveTarget program.labels machine.pc target
            let machine := machine.writeSpecial .rJ fallthrough
            pure { machine with pc }
        | .pushgo dst base offset =>
            let (count, machine) := localPushCount machine dst
            let machine := machine.pushFrame count
            let pc := alignedInstructionTarget (machine.readReg base + machine.evalSource offset)
            let machine := machine.writeSpecial .rJ fallthrough
            pure { machine with pc }
        | .pop count offsetWords =>
            machine.popFrame count.toNat offsetWords
        | .resume _ =>
            let useTrap := machine.readSpecial .rWW != 0
            let pc := if useTrap then machine.readSpecial .rWW - 4 else machine.readSpecial .rW - 4
            let restore := if useTrap then (.rBB, .rWW) else (.rB, .rW)
            let machine := machine.writeReg (regLit 255) (machine.readSpecial restore.1)
            let machine := machine.writeSpecial restore.2 0
            pure { machine with pc }
        | .save dst =>
            let machine := machine.saveContext dst
            pure { machine with pc := fallthrough }
        | .unsave src =>
            let machine ← machine.unsaveContext src
            pure { machine with pc := fallthrough }
        | .sync _ =>
            pure { machine with pc := fallthrough }
        | .trap trip x y z =>
            let yVal := machine.readReg (regLit y.toNat)
            let zVal := machine.readReg (regLit z.toNat)
            if trip then
              let machine := machine.writeSpecial .rB (machine.readReg (regLit 255))
              let machine := machine.writeReg (regLit 255) (machine.readSpecial .rJ)
              let machine := machine.writeSpecial .rW fallthrough
              let machine := machine.writeSpecial .rX (buildTrapWord 0xFF x y z)
              let machine := machine.writeSpecial .rY yVal
              let machine := machine.writeSpecial .rZ zVal
              pure { machine with pc := 0 }
            else
              let machine := machine.writeSpecial .rBB (machine.readReg (regLit 255))
              let machine := machine.writeReg (regLit 255) (machine.readSpecial .rJ)
              let machine := machine.writeSpecial .rWW fallthrough
              let machine := machine.writeSpecial .rXX (buildTrapWord 0x00 x y z)
              let machine := machine.writeSpecial .rYY yVal
              let machine := machine.writeSpecial .rZZ zVal
              pure { machine with pc := machine.readSpecial .rT }
        | .branch _ cond reg target =>
            do
              if cond.holds (machine.readReg reg) then
                let pc ← Instruction.resolveTarget program.labels machine.pc target
                pure { machine with pc }
              else
                pure { machine with pc := fallthrough }
        | .swym =>
            pure { machine with pc := fallthrough }

def run (fuel : Nat) (program : AssembledProgram) (machine : Machine := {}) : Except String Machine := do
  match fuel with
  | 0 => pure machine
  | fuel + 1 =>
      let machine ← step program machine
      if machine.halted then
        pure machine
      else
        run fuel program machine

end Machine

end KnuthMmix
