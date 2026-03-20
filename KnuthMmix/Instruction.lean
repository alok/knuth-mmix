import KnuthMmix.Memory
import KnuthMmix.Register

namespace KnuthMmix

abbrev Label := String

inductive Source
  | reg (register : Register)
  | imm (value : Byte)
  deriving DecidableEq, Repr, Inhabited

inductive BinaryOp
  | add
  | addu
  | addu2
  | addu4
  | addu8
  | addu16
  | sub
  | subu
  | or
  | orn
  | nor
  | and
  | andn
  | nand
  | xor
  | nxor
  | sl
  | slu
  | sr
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

inductive MatrixOp
  | mor
  | mxor
  deriving DecidableEq, Repr, Inhabited

inductive HintOp
  | ldvts
  | preld
  | prest
  | prego
  | syncd
  | syncid
  deriving DecidableEq, Repr, Inhabited

inductive FloatConvertOp
  | flot
  | flotu
  | sflot
  | sflotu
  deriving DecidableEq, Repr, Inhabited

inductive FloatUnaryOp
  | fix
  | fixu
  | fsqrt
  | fint
  deriving DecidableEq, Repr, Inhabited

inductive FloatBinaryOp
  | fadd
  | fsub
  | fmul
  | fdiv
  | frem
  deriving DecidableEq, Repr, Inhabited

inductive FloatCompareOp
  | fcmp
  | feql
  | fun
  | fcmpe
  | feqle
  | fune
  deriving DecidableEq, Repr, Inhabited

inductive TargetRef
  | label (name : Label)
  | offsetWords (delta : Int)
  deriving DecidableEq, Repr, Inhabited

inductive Instruction
  | set (dst src : Register)
  | setWyde (lane : WydeLane) (dst : Register) (imm : Wyde)
  | incWyde (lane : WydeLane) (dst : Register) (imm : Wyde)
  | orWyde (lane : WydeLane) (dst : Register) (imm : Wyde)
  | andnWyde (lane : WydeLane) (dst : Register) (imm : Wyde)
  | binary (op : BinaryOp) (dst lhs : Register) (rhs : Source)
  | mul (unsigned : Bool) (dst lhs : Register) (rhs : Source)
  | div (unsigned : Bool) (dst lhs : Register) (rhs : Source)
  | floatConvert (op : FloatConvertOp) (dst : Register) (src : Source)
  | floatUnary (op : FloatUnaryOp) (dst src : Register)
  | floatBinary (op : FloatBinaryOp) (dst lhs rhs : Register)
  | floatCompare (op : FloatCompareOp) (dst lhs rhs : Register)
  | neg (unsigned : Bool) (dst : Register) (imm : Byte) (rhs : Source)
  | conditionalSet (zeroElse : Bool) (cond : BranchCondition) (dst reg : Register) (src : Source)
  | byteDiff (width : Memory.Width) (dst lhs : Register) (rhs : Source)
  | mux (dst lhs : Register) (rhs : Source)
  | sadd (dst lhs : Register) (rhs : Source)
  | matrix (op : MatrixOp) (dst lhs : Register) (rhs : Source)
  | load (signed : Bool) (width : Memory.Width) (dst base : Register) (offset : Source)
  | store (signed : Bool) (width : Memory.Width) (src base : Register) (offset : Source)
  | loadShortFloat (dst base : Register) (offset : Source)
  | storeShortFloat (src base : Register) (offset : Source)
  | loadHighTetra (dst base : Register) (offset : Source)
  | storeHighTetra (src base : Register) (offset : Source)
  | storeConstantOcta (constant : Byte) (base : Register) (offset : Source)
  | compareSwap (dst base : Register) (offset : Source)
  | uncachedLoad (dst base : Register) (offset : Source)
  | uncachedStore (src base : Register) (offset : Source)
  | hint (op : HintOp) (x : Byte) (base : Register) (offset : Source)
  | get (dst : Register) (src : SpecialRegister)
  | put (dst : SpecialRegister) (src : Source)
  | geta (dst : Register) (target : TargetRef)
  | jmp (target : TargetRef)
  | go (dst base : Register) (offset : Source)
  | pushj (dst : Register) (target : TargetRef)
  | pushgo (dst base : Register) (offset : Source)
  | pop (count : Byte) (offsetWords : Int)
  | resume (kind : Byte)
  | save (dst : Register)
  | unsave (src : Register)
  | sync (kind : Byte)
  | trap (trip : Bool) (x y z : Byte)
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

def orh (dst : Register) (imm : Wyde) : Instruction := .orWyde .high dst imm
def ormh (dst : Register) (imm : Wyde) : Instruction := .orWyde .mediumHigh dst imm
def orml (dst : Register) (imm : Wyde) : Instruction := .orWyde .mediumLow dst imm
def orl (dst : Register) (imm : Wyde) : Instruction := .orWyde .low dst imm

def andnh (dst : Register) (imm : Wyde) : Instruction := .andnWyde .high dst imm
def andnmh (dst : Register) (imm : Wyde) : Instruction := .andnWyde .mediumHigh dst imm
def andnml (dst : Register) (imm : Wyde) : Instruction := .andnWyde .mediumLow dst imm
def andnl (dst : Register) (imm : Wyde) : Instruction := .andnWyde .low dst imm

private def pack (op x y z : Byte) : Tetra :=
  tetraLit (fromBigEndianBytes [op, x, y, z]).toNat

private def splitWyde (imm : Wyde) : Byte × Byte :=
  (byteLit (imm.toNat >>> 8), byteLit imm.toNat)

private def encodeFormat2 (regOpcode immOpcode dst lhs : Register) (rhs : Source) : Tetra :=
  match rhs with
  | .reg rhs => pack regOpcode dst lhs rhs
  | .imm rhs => pack immOpcode dst lhs rhs

private def laneOffset : WydeLane → Nat
  | .high => 0
  | .mediumHigh => 1
  | .mediumLow => 2
  | .low => 3

private def branchCondOffset : BranchCondition → Nat
  | .negative => 0
  | .zero => 1
  | .positive => 2
  | .odd => 3
  | .nonnegative => 4
  | .nonzero => 5
  | .nonpositive => 6
  | .even => 7

private def binaryCodes : BinaryOp → Byte × Byte
  | .add => (0x20, 0x21)
  | .addu => (0x22, 0x23)
  | .addu2 => (0x28, 0x29)
  | .addu4 => (0x2A, 0x2B)
  | .addu8 => (0x2C, 0x2D)
  | .addu16 => (0x2E, 0x2F)
  | .sub => (0x24, 0x25)
  | .subu => (0x26, 0x27)
  | .or => (0xC0, 0xC1)
  | .orn => (0xC2, 0xC3)
  | .nor => (0xC4, 0xC5)
  | .xor => (0xC6, 0xC7)
  | .and => (0xC8, 0xC9)
  | .andn => (0xCA, 0xCB)
  | .nand => (0xCC, 0xCD)
  | .nxor => (0xCE, 0xCF)
  | .sl => (0x38, 0x39)
  | .slu => (0x3A, 0x3B)
  | .sr => (0x3C, 0x3D)
  | .sru => (0x3E, 0x3F)
  | .cmp => (0x30, 0x31)
  | .cmpu => (0x32, 0x33)

private def wydeOpcodeBase : WydeLane → Nat → Byte :=
  fun lane base => byteLit (base + laneOffset lane)

private def condOpcode : Nat → BranchCondition → Bool → Byte :=
  fun base cond alt => byteLit (base + 2 * branchCondOffset cond + (if alt then 1 else 0))

private def memoryFormatOpcode (regOpcode immOpcode : Byte) (x y : Register) (z : Source) : Tetra :=
  match z with
  | .reg z => pack regOpcode x y z
  | .imm z => pack immOpcode x y z

private def hintCodes : HintOp → Byte × Byte
  | .ldvts => (0x98, 0x99)
  | .preld => (0x9A, 0x9B)
  | .prego => (0x9C, 0x9D)
  | .syncd => (0xB8, 0xB9)
  | .prest => (0xBA, 0xBB)
  | .syncid => (0xBC, 0xBD)

private def floatConvertCodes : FloatConvertOp → Byte × Byte
  | .flot => (0x08, 0x09)
  | .flotu => (0x0A, 0x0B)
  | .sflot => (0x0C, 0x0D)
  | .sflotu => (0x0E, 0x0F)

private def floatUnaryOpcode : FloatUnaryOp → Byte
  | .fix => 0x05
  | .fixu => 0x07
  | .fsqrt => 0x15
  | .fint => 0x17

private def floatBinaryOpcode : FloatBinaryOp → Byte
  | .fadd => 0x04
  | .fsub => 0x06
  | .fmul => 0x10
  | .fdiv => 0x14
  | .frem => 0x16

private def floatCompareOpcode : FloatCompareOp → Byte
  | .fcmp => 0x01
  | .feql => 0x03
  | .fun => 0x02
  | .fcmpe => 0x11
  | .feqle => 0x13
  | .fune => 0x12

private def splitSigned16 (value : Int) : Except String (Byte × Byte) := do
  if value < -(2 ^ 15 : Int) || value >= 2 ^ 16 then
    throw s!"16-bit immediate offset {value} is out of range"
  let bits : Wyde := BitVec.ofInt 16 value
  pure (byteLit (bits.toNat >>> 8), byteLit bits.toNat)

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
      pure <| pack (wydeOpcodeBase lane 0xE0) dst y z
  | .incWyde lane dst imm =>
      let (y, z) := splitWyde imm
      pure <| pack (wydeOpcodeBase lane 0xE4) dst y z
  | .orWyde lane dst imm =>
      let (y, z) := splitWyde imm
      pure <| pack (wydeOpcodeBase lane 0xE8) dst y z
  | .andnWyde lane dst imm =>
      let (y, z) := splitWyde imm
      pure <| pack (wydeOpcodeBase lane 0xEC) dst y z
  | .binary op dst lhs rhs =>
      let codes := binaryCodes op
      pure <| encodeFormat2 codes.1 codes.2 dst lhs rhs
  | .mul unsigned dst lhs rhs =>
      let codes := if unsigned then (0x1A, 0x1B) else (0x18, 0x19)
      pure <| encodeFormat2 codes.1 codes.2 dst lhs rhs
  | .div unsigned dst lhs rhs =>
      let codes := if unsigned then (0x1E, 0x1F) else (0x1C, 0x1D)
      pure <| encodeFormat2 codes.1 codes.2 dst lhs rhs
  | .floatConvert op dst src =>
      let codes := floatConvertCodes op
      pure <| encodeFormat2 codes.1 codes.2 dst 0 src
  | .floatUnary op dst src =>
      pure <| pack (floatUnaryOpcode op) dst 0 src
  | .floatBinary op dst lhs rhs =>
      pure <| pack (floatBinaryOpcode op) dst lhs rhs
  | .floatCompare op dst lhs rhs =>
      pure <| pack (floatCompareOpcode op) dst lhs rhs
  | .neg unsigned dst imm rhs =>
      let codes := if unsigned then (0x36, 0x37) else (0x34, 0x35)
      pure <| encodeFormat2 codes.1 codes.2 dst imm rhs
  | .conditionalSet zeroElse cond dst reg src =>
      let base := if zeroElse then 0x70 else 0x60
      let op := match src with | .reg _ => condOpcode base cond false | .imm _ => condOpcode base cond true
      let z := match src with | .reg r => r | .imm imm => imm
      pure <| pack op dst reg z
  | .byteDiff width dst lhs rhs =>
      let codes :=
        match width with
        | .byte => (0xD0, 0xD1)
        | .wyde => (0xD2, 0xD3)
        | .tetra => (0xD4, 0xD5)
        | .octa => (0xD6, 0xD7)
      pure <| encodeFormat2 codes.1 codes.2 dst lhs rhs
  | .mux dst lhs rhs =>
      pure <| encodeFormat2 0xD8 0xD9 dst lhs rhs
  | .sadd dst lhs rhs =>
      pure <| encodeFormat2 0xDA 0xDB dst lhs rhs
  | .matrix op dst lhs rhs =>
      let codes := match op with | .mor => (0xDC, 0xDD) | .mxor => (0xDE, 0xDF)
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
  | .loadShortFloat dst base offset =>
      pure <| encodeFormat2 0x90 0x91 dst base offset
  | .storeShortFloat src base offset =>
      pure <| encodeFormat2 0xB0 0xB1 src base offset
  | .loadHighTetra dst base offset =>
      pure <| encodeFormat2 0x92 0x93 dst base offset
  | .storeHighTetra src base offset =>
      pure <| encodeFormat2 0xB2 0xB3 src base offset
  | .storeConstantOcta constant base offset =>
      pure <| memoryFormatOpcode 0xB4 0xB5 constant base offset
  | .compareSwap dst base offset =>
      pure <| encodeFormat2 0x94 0x95 dst base offset
  | .uncachedLoad dst base offset =>
      pure <| encodeFormat2 0x96 0x97 dst base offset
  | .uncachedStore src base offset =>
      pure <| encodeFormat2 0xB6 0xB7 src base offset
  | .hint op x base offset =>
      let codes := hintCodes op
      pure <| memoryFormatOpcode codes.1 codes.2 x base offset
  | .get dst src =>
      pure <| pack 0xFE dst 0 src.code
  | .put dst src =>
      let op := match src with | .reg _ => 0xF6 | .imm _ => 0xF7
      let z := match src with | .reg r => r | .imm imm => imm
      pure <| pack op dst.code 0 z
  | .geta dst target =>
      let addr ← resolveTarget labels pc target
      let (backward, imm) ← encodeRel 16 pc addr
      let op := if backward then 0xF5 else 0xF4
      pure <| pack op dst (byteLit (imm >>> 8)) (byteLit imm)
  | .jmp target =>
      let addr ← resolveTarget labels pc target
      let (backward, imm) ← encodeRel 24 pc addr
      let op := if backward then 0xF1 else 0xF0
      pure <| pack op (byteLit (imm >>> 16)) (byteLit (imm >>> 8)) (byteLit imm)
  | .go dst base offset =>
      pure <| encodeFormat2 0x9E 0x9F dst base offset
  | .pushj dst target =>
      let addr ← resolveTarget labels pc target
      let (backward, imm) ← encodeRel 16 pc addr
      let op := if backward then 0xF3 else 0xF2
      pure <| pack op dst (byteLit (imm >>> 8)) (byteLit imm)
  | .pushgo dst base offset =>
      pure <| encodeFormat2 0xBE 0xBF dst base offset
  | .pop count offsetWords =>
      let (y, z) ← splitSigned16 offsetWords
      pure <| pack 0xF8 count y z
  | .resume kind =>
      pure <| pack 0xF9 0 0 kind
  | .save dst =>
      pure <| pack 0xFA dst 0 0
  | .unsave src =>
      pure <| pack 0xFB 0 0 src
  | .sync kind =>
      pure <| pack 0xFC 0 0 kind
  | .trap trip x y z =>
      pure <| pack (if trip then 0xFF else 0x00) x y z
  | .branch probable cond reg target =>
      let addr ← resolveTarget labels pc target
      let (backward, imm) ← encodeRel 16 pc addr
      let base := if probable then 0x50 else 0x40
      let op := condOpcode base cond backward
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
