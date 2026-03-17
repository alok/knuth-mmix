import KnuthMmix.Memory
import KnuthMmix.Register

namespace KnuthMmix

abbrev Label := String

inductive Source
  | reg (register : Register)
  | imm (value : Byte)
  deriving DecidableEq, Repr, Inhabited

inductive BinaryOp
  | addu
  | subu
  | or
  | and
  | xor
  | sl
  | sru
  | cmp
  | cmpu
  deriving DecidableEq, Repr, Inhabited

inductive BranchCondition
  | negative
  | zero
  | positive
  | odd
  | nonnegative
  | nonzero
  | nonpositive
  | even
  deriving DecidableEq, Repr, Inhabited

inductive TargetRef
  | label (name : Label)
  | offsetWords (delta : Int)
  deriving DecidableEq, Repr, Inhabited

inductive Instruction
  | set (dst src : Register)
  | setWyde (lane : WydeLane) (dst : Register) (imm : Wyde)
  | incWyde (lane : WydeLane) (dst : Register) (imm : Wyde)
  | binary (op : BinaryOp) (dst lhs : Register) (rhs : Source)
  | load (signed : Bool) (width : Memory.Width) (dst base : Register) (offset : Source)
  | store (signed : Bool) (width : Memory.Width) (src base : Register) (offset : Source)
  | get (dst : Register) (src : SpecialRegister)
  | put (dst : SpecialRegister) (src : Source)
  | jmp (target : TargetRef)
  | branch (probable : Bool) (cond : BranchCondition) (reg : Register) (target : TargetRef)
  | swym
  deriving DecidableEq, Repr, Inhabited

namespace Instruction

def seth (dst : Register) (imm : Wyde) : Instruction := .setWyde .high dst imm
def setmh (dst : Register) (imm : Wyde) : Instruction := .setWyde .mediumHigh dst imm
def setml (dst : Register) (imm : Wyde) : Instruction := .setWyde .mediumLow dst imm
def setl (dst : Register) (imm : Wyde) : Instruction := .setWyde .low dst imm

def inch (dst : Register) (imm : Wyde) : Instruction := .incWyde .high dst imm
def incmh (dst : Register) (imm : Wyde) : Instruction := .incWyde .mediumHigh dst imm
def incml (dst : Register) (imm : Wyde) : Instruction := .incWyde .mediumLow dst imm
def incl (dst : Register) (imm : Wyde) : Instruction := .incWyde .low dst imm

private def pack (op x y z : Byte) : Tetra :=
  tetraLit (fromBigEndianBytes [op, x, y, z]).toNat

private def splitWyde (imm : Wyde) : Byte × Byte :=
  (byteLit (imm.toNat >>> 8), byteLit imm.toNat)

private def encodeFormat2 (regOpcode immOpcode dst lhs : Register) (rhs : Source) : Tetra :=
  match rhs with
  | .reg rhs => pack regOpcode dst lhs rhs
  | .imm rhs => pack immOpcode dst lhs rhs

private def encodeRel (bits : Nat) (pc target : Address) : Except String (Bool × Nat) := do
  let deltaBytes := Int.ofNat target.toNat - Int.ofNat pc.toNat
  if deltaBytes % 4 != 0 then
    throw s!"unaligned relative target {target} from pc {pc}"
  let deltaWords := deltaBytes / 4
  let bound := Int.ofNat (2 ^ bits)
  if deltaWords < 0 then
    let encoded := deltaWords + bound
    if encoded < 0 then
      throw s!"relative target {target} is out of range for {bits}-bit backward encoding"
    let value := Int.toNat encoded
    if value < 2 ^ bits then
      pure (true, value)
    else
      throw s!"relative target {target} is out of range for {bits}-bit backward encoding"
  else
    let value := Int.toNat deltaWords
    if value < 2 ^ bits then
      pure (false, value)
    else
      throw s!"relative target {target} is out of range for {bits}-bit forward encoding"

def resolveTarget (labels : Std.HashMap Label Address) (pc : Address) : TargetRef → Except String Address
  | .label name =>
      match labels.get? name with
      | some addr => pure addr
      | none => throw s!"unknown MMIX label `{name}`"
  | .offsetWords delta =>
      pure (BitVec.ofInt 64 (Int.ofNat pc.toNat + 4 * delta))

def encodeAt (labels : Std.HashMap Label Address) (pc : Address) (instruction : Instruction) :
    Except String Tetra := do
  match instruction with
  | .set dst src =>
      pure <| encodeFormat2 0xC0 0xC1 dst src (.imm 0)
  | .setWyde lane dst imm =>
      let (y, z) := splitWyde imm
      let op :=
        match lane with
        | .high => 0xE0
        | .mediumHigh => 0xE1
        | .mediumLow => 0xE2
        | .low => 0xE3
      pure <| pack op dst y z
  | .incWyde lane dst imm =>
      let (y, z) := splitWyde imm
      let op :=
        match lane with
        | .high => 0xE4
        | .mediumHigh => 0xE5
        | .mediumLow => 0xE6
        | .low => 0xE7
      pure <| pack op dst y z
  | .binary op dst lhs rhs =>
      let codes :=
        match op with
        | .addu => (0x22, 0x23)
        | .subu => (0x26, 0x27)
        | .or => (0xC0, 0xC1)
        | .and => (0xC8, 0xC9)
        | .xor => (0xC6, 0xC7)
        | .sl => (0x38, 0x39)
        | .sru => (0x3E, 0x3F)
        | .cmp => (0x30, 0x31)
        | .cmpu => (0x32, 0x33)
      pure <| encodeFormat2 codes.1 codes.2 dst lhs rhs
  | .load signed width dst base offset =>
      let codes :=
        match width, signed with
        | .byte, true => (0x80, 0x81)
        | .byte, false => (0x82, 0x83)
        | .wyde, true => (0x84, 0x85)
        | .wyde, false => (0x86, 0x87)
        | .tetra, true => (0x88, 0x89)
        | .tetra, false => (0x8A, 0x8B)
        | .octa, true => (0x8C, 0x8D)
        | .octa, false => (0x8E, 0x8F)
      pure <| encodeFormat2 codes.1 codes.2 dst base offset
  | .store signed width src base offset =>
      let codes :=
        match width, signed with
        | .byte, true => (0xA0, 0xA1)
        | .byte, _ => (0xA2, 0xA3)
        | .wyde, true => (0xA4, 0xA5)
        | .wyde, _ => (0xA6, 0xA7)
        | .tetra, true => (0xA8, 0xA9)
        | .tetra, _ => (0xAA, 0xAB)
        | .octa, true => (0xAC, 0xAD)
        | .octa, _ => (0xAE, 0xAF)
      pure <| encodeFormat2 codes.1 codes.2 src base offset
  | .get dst src =>
      pure <| pack 0xFE dst 0 src.code
  | .put dst src =>
      let op := match src with | .reg _ => 0xF6 | .imm _ => 0xF7
      let z := match src with | .reg r => r | .imm imm => imm
      pure <| pack op dst.code 0 z
  | .jmp target =>
      let addr ← resolveTarget labels pc target
      let (backward, imm) ← encodeRel 24 pc addr
      let op := if backward then 0xF1 else 0xF0
      pure <| pack op (byteLit (imm >>> 16)) (byteLit (imm >>> 8)) (byteLit imm)
  | .branch probable cond reg target =>
      let addr ← resolveTarget labels pc target
      let (backward, imm) ← encodeRel 16 pc addr
      let op :=
        match probable, cond, backward with
        | false, .negative, false => 0x40
        | false, .negative, true => 0x41
        | false, .zero, false => 0x42
        | false, .zero, true => 0x43
        | false, .positive, false => 0x44
        | false, .positive, true => 0x45
        | false, .odd, false => 0x46
        | false, .odd, true => 0x47
        | false, .nonnegative, false => 0x48
        | false, .nonnegative, true => 0x49
        | false, .nonzero, false => 0x4A
        | false, .nonzero, true => 0x4B
        | false, .nonpositive, false => 0x4C
        | false, .nonpositive, true => 0x4D
        | false, .even, false => 0x4E
        | false, .even, true => 0x4F
        | true, .negative, false => 0x50
        | true, .negative, true => 0x51
        | true, .zero, false => 0x52
        | true, .zero, true => 0x53
        | true, .positive, false => 0x54
        | true, .positive, true => 0x55
        | true, .odd, false => 0x56
        | true, .odd, true => 0x57
        | true, .nonnegative, false => 0x58
        | true, .nonnegative, true => 0x59
        | true, .nonzero, false => 0x5A
        | true, .nonzero, true => 0x5B
        | true, .nonpositive, false => 0x5C
        | true, .nonpositive, true => 0x5D
        | true, .even, false => 0x5E
        | true, .even, true => 0x5F
      pure <| pack op reg (byteLit (imm >>> 8)) (byteLit imm)
  | .swym =>
      pure <| pack 0xFD 0 0 0

end Instruction

inductive Statement
  | label (name : Label)
  | instruction (instruction : Instruction)
  deriving DecidableEq, Repr, Inhabited

abbrev Program := List Statement

structure AssembledProgram where
  labels : Std.HashMap Label Address
  code : Array Instruction
  deriving Repr

namespace Program

def materialize (dst : Register) (value : Octa) : Program :=
  [ .instruction (.seth dst (highWyde value))
  , .instruction (.incmh dst (mediumHighWyde value))
  , .instruction (.incml dst (mediumLowWyde value))
  , .instruction (.incl dst (lowWyde value))
  ]

private def assembleGo (labels : Std.HashMap Label Address) (pc : Address)
    (codeRev : List Instruction) : Program → Except String AssembledProgram
  | [] =>
      pure { labels, code := codeRev.reverse.toArray }
  | .label name :: rest =>
      if labels.contains name then
        throw s!"duplicate MMIX label `{name}`"
      else
        assembleGo (labels.insert name pc) pc codeRev rest
  | .instruction instruction :: rest =>
      assembleGo labels (pc + 4) (instruction :: codeRev) rest

def assemble (program : Program) : Except String AssembledProgram :=
  assembleGo {} 0 [] program

private def encodeGo (labels : Std.HashMap Label Address) (pc : Address)
    (wordsRev : List Tetra) : List Instruction → Except String (Array Tetra)
  | [] => pure wordsRev.reverse.toArray
  | instruction :: rest => do
      let word ← instruction.encodeAt labels pc
      encodeGo labels (pc + 4) (word :: wordsRev) rest

def encode (program : Program) : Except String (Array Tetra) := do
  let assembled ← assemble program
  encodeGo assembled.labels 0 [] assembled.code.toList

end Program

namespace AssembledProgram

def fetch? (program : AssembledProgram) (pc : Address) : Option Instruction :=
  if pc.toNat % 4 = 0 then
    program.code[pc.toNat / 4]?
  else
    none

end AssembledProgram

end KnuthMmix
