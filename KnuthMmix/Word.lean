import Std

namespace KnuthMmix

/-- An 8-bit MMIX byte. -/
abbrev Byte := BitVec 8

/-- A 16-bit MMIX wyde. -/
abbrev Wyde := BitVec 16

/-- A 32-bit MMIX tetra. -/
abbrev Tetra := BitVec 32

/-- A 64-bit MMIX octa. -/
abbrev Octa := BitVec 64

/-- MMIX addresses are 64-bit unsigned values. -/
abbrev Address := Octa

/-- MMIX general-purpose registers are addressed by an 8-bit index. -/
abbrev Register := Byte

def byteLit (n : Nat) : Byte := BitVec.ofNat 8 n
def wydeLit (n : Nat) : Wyde := BitVec.ofNat 16 n
def tetraLit (n : Nat) : Tetra := BitVec.ofNat 32 n
def octaLit (n : Nat) : Octa := BitVec.ofNat 64 n
def regLit (n : Nat) : Register := BitVec.ofNat 8 n

/-- The four 16-bit lanes of an octa, named the way MMIX names the corresponding instructions. -/
inductive WydeLane
  | high
  | mediumHigh
  | mediumLow
  | low
  deriving DecidableEq, Repr, Inhabited

namespace WydeLane

def shiftBits : WydeLane → Nat
  | .high => 48
  | .mediumHigh => 32
  | .mediumLow => 16
  | .low => 0

def inject (lane : WydeLane) (imm : Wyde) : Octa :=
  (BitVec.zeroExtend 64 imm) <<< lane.shiftBits

end WydeLane

def wydeAt (value : Octa) (lane : WydeLane) : Wyde :=
  BitVec.ofNat 16 (value.toNat >>> lane.shiftBits)

def highWyde (value : Octa) : Wyde := wydeAt value .high
def mediumHighWyde (value : Octa) : Wyde := wydeAt value .mediumHigh
def mediumLowWyde (value : Octa) : Wyde := wydeAt value .mediumLow
def lowWyde (value : Octa) : Wyde := wydeAt value .low

def zeroExtendByte (value : Byte) : Octa := BitVec.zeroExtend 64 value
def zeroExtendWyde (value : Wyde) : Octa := BitVec.zeroExtend 64 value
def zeroExtendTetra (value : Tetra) : Octa := BitVec.zeroExtend 64 value

def signExtendByte (value : Byte) : Octa := BitVec.signExtend 64 value
def signExtendWyde (value : Wyde) : Octa := BitVec.signExtend 64 value
def signExtendTetra (value : Tetra) : Octa := BitVec.signExtend 64 value

def lowByte (value : Octa) : Byte := BitVec.ofNat 8 value.toNat

/-- Convert a big-endian byte sequence into an octa. -/
def fromBigEndianBytes (bytes : List Byte) : Octa :=
  bytes.foldl (fun acc byte => (acc <<< 8) ||| zeroExtendByte byte) (0 : Octa)

/-- The low `count` bytes of `value`, emitted in big-endian order. -/
def bigEndianBytes (count : Nat) (value : Octa) : List Byte :=
  (List.range count).map fun i =>
    BitVec.ofNat 8 (value.toNat >>> ((count - 1 - i) * 8))

/-- MMIX rounds unaligned addresses down to the required alignment for many memory operations. -/
def alignDown (addr : Address) (alignment : Nat) : Address :=
  octaLit (addr.toNat - addr.toNat % alignment)

def signedCompare (lhs rhs : Octa) : Octa :=
  if lhs.toInt < rhs.toInt then
    BitVec.ofInt 64 (-1)
  else if rhs.toInt < lhs.toInt then
    1
  else
    0

def unsignedCompare (lhs rhs : Octa) : Octa :=
  if lhs.toNat < rhs.toNat then
    BitVec.ofInt 64 (-1)
  else if rhs.toNat < lhs.toNat then
    1
  else
    0

end KnuthMmix
