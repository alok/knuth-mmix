import KnuthMmix.Word

namespace KnuthMmix

/-- A sparse MMIX memory image backed by a hash map. Unwritten bytes read back as zero. -/
abbrev Memory := Std.HashMap Address Byte

namespace Memory

def empty : Memory := {}

instance : EmptyCollection Memory where
  emptyCollection := empty

def readByte (memory : Memory) (addr : Address) : Byte :=
  memory.getD addr 0

def writeByte (memory : Memory) (addr : Address) (value : Byte) : Memory :=
  memory.insert addr value

inductive Width
  | byte
  | wyde
  | tetra
  | octa
  deriving DecidableEq, Repr, Inhabited

namespace Width

def bytes : Width → Nat
  | .byte => 1
  | .wyde => 2
  | .tetra => 4
  | .octa => 8

def bits (width : Width) : Nat := width.bytes * 8

def alignedBase (width : Width) (addr : Address) : Address :=
  alignDown addr width.bytes

end Width

private def readBytes (memory : Memory) (base : Address) : List Nat → List Byte
  | [] => []
  | i :: is => readByte memory (base + octaLit i) :: readBytes memory base is

private def writeBytes (memory : Memory) (base : Address) (offset : Nat) : List Byte → Memory
  | [] => memory
  | byte :: rest =>
      let memory' := writeByte memory (base + octaLit offset) byte
      writeBytes memory' base (offset + 1) rest

def readUnsigned (memory : Memory) (width : Width) (addr : Address) : Octa :=
  let base := width.alignedBase addr
  fromBigEndianBytes (readBytes memory base (List.range width.bytes))

def readSigned (memory : Memory) (width : Width) (addr : Address) : Octa :=
  match width with
  | .byte => signExtendByte (BitVec.ofNat 8 (readUnsigned memory width addr).toNat)
  | .wyde => signExtendWyde (BitVec.ofNat 16 (readUnsigned memory width addr).toNat)
  | .tetra => signExtendTetra (BitVec.ofNat 32 (readUnsigned memory width addr).toNat)
  | .octa => readUnsigned memory width addr

def writeUnsigned (memory : Memory) (width : Width) (addr : Address) (value : Octa) : Memory :=
  let base := width.alignedBase addr
  writeBytes memory base 0 (bigEndianBytes width.bytes value)

end Memory

end KnuthMmix
