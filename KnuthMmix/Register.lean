import KnuthMmix.Word

namespace KnuthMmix

/-- The 32 MMIX special registers, following Knuth's naming. -/
inductive SpecialRegister
  | rB
  | rD
  | rE
  | rH
  | rJ
  | rM
  | rR
  | rBB
  | rC
  | rN
  | rO
  | rS
  | rI
  | rT
  | rTT
  | rK
  | rQ
  | rU
  | rV
  | rG
  | rL
  | rA
  | rF
  | rP
  | rW
  | rX
  | rY
  | rZ
  | rWW
  | rXX
  | rYY
  | rZZ
  deriving DecidableEq, Repr, Inhabited

namespace SpecialRegister

def code : SpecialRegister → Byte
  | .rB => 0
  | .rD => 1
  | .rE => 2
  | .rH => 3
  | .rJ => 4
  | .rM => 5
  | .rR => 6
  | .rBB => 7
  | .rC => 8
  | .rN => 9
  | .rO => 10
  | .rS => 11
  | .rI => 12
  | .rT => 13
  | .rTT => 14
  | .rK => 15
  | .rQ => 16
  | .rU => 17
  | .rV => 18
  | .rG => 19
  | .rL => 20
  | .rA => 21
  | .rF => 22
  | .rP => 23
  | .rW => 24
  | .rX => 25
  | .rY => 26
  | .rZ => 27
  | .rWW => 28
  | .rXX => 29
  | .rYY => 30
  | .rZZ => 31

def name : SpecialRegister → String
  | .rB => "rB"
  | .rD => "rD"
  | .rE => "rE"
  | .rH => "rH"
  | .rJ => "rJ"
  | .rM => "rM"
  | .rR => "rR"
  | .rBB => "rBB"
  | .rC => "rC"
  | .rN => "rN"
  | .rO => "rO"
  | .rS => "rS"
  | .rI => "rI"
  | .rT => "rT"
  | .rTT => "rTT"
  | .rK => "rK"
  | .rQ => "rQ"
  | .rU => "rU"
  | .rV => "rV"
  | .rG => "rG"
  | .rL => "rL"
  | .rA => "rA"
  | .rF => "rF"
  | .rP => "rP"
  | .rW => "rW"
  | .rX => "rX"
  | .rY => "rY"
  | .rZ => "rZ"
  | .rWW => "rWW"
  | .rXX => "rXX"
  | .rYY => "rYY"
  | .rZZ => "rZZ"

instance : ToString SpecialRegister where
  toString := name

end SpecialRegister

end KnuthMmix
