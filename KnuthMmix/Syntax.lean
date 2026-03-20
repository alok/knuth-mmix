import KnuthMmix.Machine

open Lean Macro

namespace KnuthMmix

declare_syntax_cat mmixReg
declare_syntax_cat mmixSrc
declare_syntax_cat mmixTarget
declare_syntax_cat mmixOffset
declare_syntax_cat mmixSpecReg
declare_syntax_cat mmixStmt

syntax "$" num : mmixReg
syntax mmixReg : mmixSrc
syntax num : mmixSrc
syntax ident : mmixTarget
syntax num : mmixTarget
syntax "-" num : mmixTarget
syntax num : mmixOffset
syntax "-" num : mmixOffset

syntax "rB" : mmixSpecReg
syntax "rD" : mmixSpecReg
syntax "rE" : mmixSpecReg
syntax "rH" : mmixSpecReg
syntax "rJ" : mmixSpecReg
syntax "rM" : mmixSpecReg
syntax "rR" : mmixSpecReg
syntax "rBB" : mmixSpecReg
syntax "rC" : mmixSpecReg
syntax "rN" : mmixSpecReg
syntax "rO" : mmixSpecReg
syntax "rS" : mmixSpecReg
syntax "rI" : mmixSpecReg
syntax "rT" : mmixSpecReg
syntax "rTT" : mmixSpecReg
syntax "rK" : mmixSpecReg
syntax "rQ" : mmixSpecReg
syntax "rU" : mmixSpecReg
syntax "rV" : mmixSpecReg
syntax "rG" : mmixSpecReg
syntax "rL" : mmixSpecReg
syntax "rA" : mmixSpecReg
syntax "rF" : mmixSpecReg
syntax "rP" : mmixSpecReg
syntax "rW" : mmixSpecReg
syntax "rX" : mmixSpecReg
syntax "rY" : mmixSpecReg
syntax "rZ" : mmixSpecReg
syntax "rWW" : mmixSpecReg
syntax "rXX" : mmixSpecReg
syntax "rYY" : mmixSpecReg
syntax "rZZ" : mmixSpecReg

syntax ident ":" : mmixStmt
syntax "SET" mmixReg ", " mmixReg : mmixStmt
syntax "SET" mmixReg ", " num : mmixStmt
syntax "SETL" mmixReg ", " num : mmixStmt
syntax "SETML" mmixReg ", " num : mmixStmt
syntax "SETMH" mmixReg ", " num : mmixStmt
syntax "SETH" mmixReg ", " num : mmixStmt
syntax "INCL" mmixReg ", " num : mmixStmt
syntax "INCML" mmixReg ", " num : mmixStmt
syntax "INCMH" mmixReg ", " num : mmixStmt
syntax "INCH" mmixReg ", " num : mmixStmt
syntax "ORL" mmixReg ", " num : mmixStmt
syntax "ORML" mmixReg ", " num : mmixStmt
syntax "ORMH" mmixReg ", " num : mmixStmt
syntax "ORH" mmixReg ", " num : mmixStmt
syntax "ANDNL" mmixReg ", " num : mmixStmt
syntax "ANDNML" mmixReg ", " num : mmixStmt
syntax "ANDNMH" mmixReg ", " num : mmixStmt
syntax "ANDNH" mmixReg ", " num : mmixStmt
syntax "ADD" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ADDU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "FLOT" mmixReg ", " mmixSrc : mmixStmt
syntax "FLOTU" mmixReg ", " mmixSrc : mmixStmt
syntax "SFLOT" mmixReg ", " mmixSrc : mmixStmt
syntax "SFLOTU" mmixReg ", " mmixSrc : mmixStmt
syntax "FIX" mmixReg ", " mmixReg : mmixStmt
syntax "FIXU" mmixReg ", " mmixReg : mmixStmt
syntax "FADD" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FSUB" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FMUL" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FDIV" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FREM" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FSQRT" mmixReg ", " mmixReg : mmixStmt
syntax "FINT" mmixReg ", " mmixReg : mmixStmt
syntax "FCMP" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FEQL" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FUN" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FCMPE" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FEQLE" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "FUNE" mmixReg ", " mmixReg ", " mmixReg : mmixStmt
syntax "MUL" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "MULU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "DIV" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "DIVU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ADDU2" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ADDU4" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ADDU8" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ADDU16" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDA" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "SUB" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "SUBU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "NEG" mmixReg ", " num ", " mmixSrc : mmixStmt
syntax "NEGU" mmixReg ", " num ", " mmixSrc : mmixStmt
syntax "OR" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ORN" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "NOR" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "AND" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ANDN" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "NAND" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "XOR" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "NXOR" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "SL" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "SLU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "SR" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "SRU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CMP" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CMPU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CSN" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CSZ" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CSP" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CSOD" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CSNN" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CSNZ" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CSNP" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CSEV" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ZSN" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ZSZ" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ZSP" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ZSOD" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ZSNN" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ZSNZ" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ZSNP" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ZSEV" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "BDIF" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "WDIF" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "TDIF" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "ODIF" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "MUX" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "SADD" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "MOR" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "MXOR" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDB" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDBU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDSF" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDHT" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "CSWAP" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDUNC" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDVTS" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "PRELD" num ", " mmixReg ", " mmixSrc : mmixStmt
syntax "PREGO" num ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDW" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDWU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDT" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDTU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDO" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "LDOU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STB" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STBU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STSF" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STHT" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STCO" num ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STUNC" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "SYNCD" num ", " mmixReg ", " mmixSrc : mmixStmt
syntax "PREST" num ", " mmixReg ", " mmixSrc : mmixStmt
syntax "SYNCID" num ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STW" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STWU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STT" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STTU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STO" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "STOU" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "GET" mmixReg ", " mmixSpecReg : mmixStmt
syntax "PUT" mmixSpecReg ", " mmixSrc : mmixStmt
syntax "GETA" mmixReg ", " mmixTarget : mmixStmt
syntax "JMP" mmixTarget : mmixStmt
syntax "GO" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "PUSHJ" mmixReg ", " mmixTarget : mmixStmt
syntax "PUSHGO" mmixReg ", " mmixReg ", " mmixSrc : mmixStmt
syntax "POP" num ", " mmixOffset : mmixStmt
syntax "RESUME" num : mmixStmt
syntax "SAVE" mmixReg ", " num : mmixStmt
syntax "UNSAVE" mmixReg : mmixStmt
syntax "SYNC" num : mmixStmt
syntax "TRIP" num ", " num ", " num : mmixStmt
syntax "TRAP" num ", " num ", " num : mmixStmt
syntax "BN" mmixReg ", " mmixTarget : mmixStmt
syntax "BZ" mmixReg ", " mmixTarget : mmixStmt
syntax "BP" mmixReg ", " mmixTarget : mmixStmt
syntax "BOD" mmixReg ", " mmixTarget : mmixStmt
syntax "BNN" mmixReg ", " mmixTarget : mmixStmt
syntax "BNZ" mmixReg ", " mmixTarget : mmixStmt
syntax "BNP" mmixReg ", " mmixTarget : mmixStmt
syntax "BEV" mmixReg ", " mmixTarget : mmixStmt
syntax "PBN" mmixReg ", " mmixTarget : mmixStmt
syntax "PBZ" mmixReg ", " mmixTarget : mmixStmt
syntax "PBP" mmixReg ", " mmixTarget : mmixStmt
syntax "PBOD" mmixReg ", " mmixTarget : mmixStmt
syntax "PBNN" mmixReg ", " mmixTarget : mmixStmt
syntax "PBNZ" mmixReg ", " mmixTarget : mmixStmt
syntax "PBNP" mmixReg ", " mmixTarget : mmixStmt
syntax "PBEV" mmixReg ", " mmixTarget : mmixStmt
syntax "SWYM" : mmixStmt

/-- Quasiquote a semicolon-delimited fragment of MMIX assembly into a `Program`. -/
syntax "[mmix|" sepBy(mmixStmt, ";") "]" : term

private def regTerm : TSyntax `mmixReg → MacroM (TSyntax `term)
  | `(mmixReg| $$n:num) => `(regLit $(quote n.getNat))
  | stx => Macro.throwErrorAt stx "invalid MMIX register"

private def srcTerm : TSyntax `mmixSrc → MacroM (TSyntax `term)
  | `(mmixSrc| $r:mmixReg) => do
      let r ← regTerm r
      `(Source.reg $r)
  | `(mmixSrc| $n:num) => `(Source.imm (byteLit $(quote n.getNat)))
  | stx => Macro.throwErrorAt stx "invalid MMIX source operand"

private def targetTerm : TSyntax `mmixTarget → MacroM (TSyntax `term)
  | `(mmixTarget| $label:ident) => `(TargetRef.label $(quote label.getId.toString))
  | `(mmixTarget| $n:num) => `(TargetRef.offsetWords (Int.ofNat $(quote n.getNat)))
  | `(mmixTarget| -$n:num) => `(TargetRef.offsetWords (Int.negOfNat $(quote n.getNat)))
  | stx => Macro.throwErrorAt stx "invalid MMIX jump target"

private def offsetTerm : TSyntax `mmixOffset → MacroM (TSyntax `term)
  | `(mmixOffset| $n:num) => `(Int.ofNat $(quote n.getNat))
  | `(mmixOffset| -$n:num) => `(Int.negOfNat $(quote n.getNat))
  | stx => Macro.throwErrorAt stx "invalid MMIX relative offset"

private def specRegTerm : TSyntax `mmixSpecReg → MacroM (TSyntax `term)
  | `(mmixSpecReg| rB) => `(SpecialRegister.rB)
  | `(mmixSpecReg| rD) => `(SpecialRegister.rD)
  | `(mmixSpecReg| rE) => `(SpecialRegister.rE)
  | `(mmixSpecReg| rH) => `(SpecialRegister.rH)
  | `(mmixSpecReg| rJ) => `(SpecialRegister.rJ)
  | `(mmixSpecReg| rM) => `(SpecialRegister.rM)
  | `(mmixSpecReg| rR) => `(SpecialRegister.rR)
  | `(mmixSpecReg| rBB) => `(SpecialRegister.rBB)
  | `(mmixSpecReg| rC) => `(SpecialRegister.rC)
  | `(mmixSpecReg| rN) => `(SpecialRegister.rN)
  | `(mmixSpecReg| rO) => `(SpecialRegister.rO)
  | `(mmixSpecReg| rS) => `(SpecialRegister.rS)
  | `(mmixSpecReg| rI) => `(SpecialRegister.rI)
  | `(mmixSpecReg| rT) => `(SpecialRegister.rT)
  | `(mmixSpecReg| rTT) => `(SpecialRegister.rTT)
  | `(mmixSpecReg| rK) => `(SpecialRegister.rK)
  | `(mmixSpecReg| rQ) => `(SpecialRegister.rQ)
  | `(mmixSpecReg| rU) => `(SpecialRegister.rU)
  | `(mmixSpecReg| rV) => `(SpecialRegister.rV)
  | `(mmixSpecReg| rG) => `(SpecialRegister.rG)
  | `(mmixSpecReg| rL) => `(SpecialRegister.rL)
  | `(mmixSpecReg| rA) => `(SpecialRegister.rA)
  | `(mmixSpecReg| rF) => `(SpecialRegister.rF)
  | `(mmixSpecReg| rP) => `(SpecialRegister.rP)
  | `(mmixSpecReg| rW) => `(SpecialRegister.rW)
  | `(mmixSpecReg| rX) => `(SpecialRegister.rX)
  | `(mmixSpecReg| rY) => `(SpecialRegister.rY)
  | `(mmixSpecReg| rZ) => `(SpecialRegister.rZ)
  | `(mmixSpecReg| rWW) => `(SpecialRegister.rWW)
  | `(mmixSpecReg| rXX) => `(SpecialRegister.rXX)
  | `(mmixSpecReg| rYY) => `(SpecialRegister.rYY)
  | `(mmixSpecReg| rZZ) => `(SpecialRegister.rZZ)
  | stx => Macro.throwErrorAt stx "invalid MMIX special register"

private def widthTerm : Memory.Width → MacroM (TSyntax `term)
  | .byte => `(Memory.Width.byte)
  | .wyde => `(Memory.Width.wyde)
  | .tetra => `(Memory.Width.tetra)
  | .octa => `(Memory.Width.octa)

private def instructionProgram (instruction : TSyntax `term) : MacroM (TSyntax `term) :=
  `(([Statement.instruction $instruction] : Program))

private def loadTerm (signed : Bool) (width : Memory.Width)
    (dst base : TSyntax `mmixReg) (offset : TSyntax `mmixSrc) : MacroM (TSyntax `term) :=
  do
    let width ← widthTerm width
    let dst ← regTerm dst
    let base ← regTerm base
    let offset ← srcTerm offset
    instructionProgram (← `(Instruction.load $(quote signed) $width $dst $base $offset))

private def storeTerm (signed : Bool) (width : Memory.Width)
    (src base : TSyntax `mmixReg) (offset : TSyntax `mmixSrc) : MacroM (TSyntax `term) :=
  do
    let width ← widthTerm width
    let src ← regTerm src
    let base ← regTerm base
    let offset ← srcTerm offset
    instructionProgram (← `(Instruction.store $(quote signed) $width $src $base $offset))

private def setWydeStmt (ctorName : Name) (dst : TSyntax `mmixReg) (imm : TSyntax `num) :
    MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let immNat := imm.getNat
  let ctor := mkIdent ctorName
  instructionProgram (← `($ctor $dst (wydeLit $(quote immNat))))

private def negStmt (unsigned : Bool) (dst : TSyntax `mmixReg) (imm : TSyntax `num)
    (rhs : TSyntax `mmixSrc) : MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let immNat := imm.getNat
  let rhs ← srcTerm rhs
  instructionProgram (← `(Instruction.neg $(quote unsigned) $dst (byteLit $(quote immNat)) $rhs))

private def mulDivStmt (unsigned : Bool) (isDiv : Bool) (dst lhs : TSyntax `mmixReg)
    (rhs : TSyntax `mmixSrc) : MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let lhs ← regTerm lhs
  let rhs ← srcTerm rhs
  if isDiv then
    instructionProgram (← `(Instruction.div $(quote unsigned) $dst $lhs $rhs))
  else
    instructionProgram (← `(Instruction.mul $(quote unsigned) $dst $lhs $rhs))

private def floatConvertStmt (ctorName : Name) (dst : TSyntax `mmixReg) (src : TSyntax `mmixSrc) :
    MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let src ← srcTerm src
  let ctor := mkIdent ctorName
  instructionProgram (← `(Instruction.floatConvert $ctor $dst $src))

private def setLiteralStmt (dst : TSyntax `mmixReg) (imm : TSyntax `num) :
    MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let immNat := imm.getNat
  `(Program.materialize $dst (octaLit $(quote immNat)))

private def binaryStmt (ctorName : Name) (dst lhs : TSyntax `mmixReg) (rhs : TSyntax `mmixSrc) :
    MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let lhs ← regTerm lhs
  let rhs ← srcTerm rhs
  let ctor := mkIdent ctorName
  instructionProgram (← `(Instruction.binary $ctor $dst $lhs $rhs))

private def byteDiffStmt (width : Memory.Width) (dst lhs : TSyntax `mmixReg)
    (rhs : TSyntax `mmixSrc) : MacroM (TSyntax `term) := do
  let width ← widthTerm width
  let dst ← regTerm dst
  let lhs ← regTerm lhs
  let rhs ← srcTerm rhs
  instructionProgram (← `(Instruction.byteDiff $width $dst $lhs $rhs))

private def matrixStmt (ctorName : Name) (dst lhs : TSyntax `mmixReg)
    (rhs : TSyntax `mmixSrc) : MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let lhs ← regTerm lhs
  let rhs ← srcTerm rhs
  let ctor := mkIdent ctorName
  instructionProgram (← `(Instruction.matrix $ctor $dst $lhs $rhs))

private def simpleTernaryStmt (ctorName : Name) (dst lhs : TSyntax `mmixReg)
    (rhs : TSyntax `mmixSrc) : MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let lhs ← regTerm lhs
  let rhs ← srcTerm rhs
  let ctor := mkIdent ctorName
  instructionProgram (← `($ctor $dst $lhs $rhs))

private def conditionalSetStmt (zeroElse : Bool) (condName : Name)
    (dst reg : TSyntax `mmixReg) (src : TSyntax `mmixSrc) : MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let reg ← regTerm reg
  let src ← srcTerm src
  let cond := mkIdent condName
  instructionProgram (← `(Instruction.conditionalSet $(quote zeroElse) $cond $dst $reg $src))

private def floatUnaryStmt (ctorName : Name) (dst src : TSyntax `mmixReg) :
    MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let src ← regTerm src
  let ctor := mkIdent ctorName
  instructionProgram (← `(Instruction.floatUnary $ctor $dst $src))

private def floatBinaryStmt (ctorName : Name) (dst lhs rhs : TSyntax `mmixReg) :
    MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let lhs ← regTerm lhs
  let rhs ← regTerm rhs
  let ctor := mkIdent ctorName
  instructionProgram (← `(Instruction.floatBinary $ctor $dst $lhs $rhs))

private def floatCompareStmt (ctorName : Name) (dst lhs rhs : TSyntax `mmixReg) :
    MacroM (TSyntax `term) := do
  let dst ← regTerm dst
  let lhs ← regTerm lhs
  let rhs ← regTerm rhs
  let ctor := mkIdent ctorName
  instructionProgram (← `(Instruction.floatCompare $ctor $dst $lhs $rhs))

private def branchStmt (probable : Bool) (condName : Name)
    (reg : TSyntax `mmixReg) (target : TSyntax `mmixTarget) : MacroM (TSyntax `term) := do
  let reg ← regTerm reg
  let target ← targetTerm target
  let cond := mkIdent condName
  instructionProgram (← `(Instruction.branch $(quote probable) $cond $reg $target))

private def hintStmt (ctorName : Name) (x : TSyntax `term) (base : TSyntax `mmixReg)
    (offset : TSyntax `mmixSrc) : MacroM (TSyntax `term) := do
  let op := mkIdent ctorName
  let base ← regTerm base
  let offset ← srcTerm offset
  instructionProgram (← `(Instruction.hint $op $x $base $offset))

private def stmtTerm : TSyntax `mmixStmt → MacroM (TSyntax `term)
  | `(mmixStmt| $label:ident :) => do
      `(([Statement.label $(quote label.getId.toString)] : Program))
  | `(mmixStmt| SET $dst:mmixReg, $src:mmixReg) => do
      let dst ← regTerm dst
      let src ← regTerm src
      instructionProgram (← `(Instruction.set $dst $src))
  | `(mmixStmt| SET $dst:mmixReg, $imm:num) =>
      setLiteralStmt dst imm
  | `(mmixStmt| SETL $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.setl dst imm
  | `(mmixStmt| SETML $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.setml dst imm
  | `(mmixStmt| SETMH $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.setmh dst imm
  | `(mmixStmt| SETH $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.seth dst imm
  | `(mmixStmt| INCL $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.incl dst imm
  | `(mmixStmt| INCML $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.incml dst imm
  | `(mmixStmt| INCMH $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.incmh dst imm
  | `(mmixStmt| INCH $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.inch dst imm
  | `(mmixStmt| ORL $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.orl dst imm
  | `(mmixStmt| ORML $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.orml dst imm
  | `(mmixStmt| ORMH $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.ormh dst imm
  | `(mmixStmt| ORH $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.orh dst imm
  | `(mmixStmt| ANDNL $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.andnl dst imm
  | `(mmixStmt| ANDNML $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.andnml dst imm
  | `(mmixStmt| ANDNMH $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.andnmh dst imm
  | `(mmixStmt| ANDNH $dst:mmixReg, $imm:num) =>
      setWydeStmt ``Instruction.andnh dst imm
  | `(mmixStmt| ADD $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.add dst lhs rhs
  | `(mmixStmt| ADDU $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.addu dst lhs rhs
  | `(mmixStmt| FLOT $dst:mmixReg, $src:mmixSrc) =>
      floatConvertStmt ``FloatConvertOp.flot dst src
  | `(mmixStmt| FLOTU $dst:mmixReg, $src:mmixSrc) =>
      floatConvertStmt ``FloatConvertOp.flotu dst src
  | `(mmixStmt| SFLOT $dst:mmixReg, $src:mmixSrc) =>
      floatConvertStmt ``FloatConvertOp.sflot dst src
  | `(mmixStmt| SFLOTU $dst:mmixReg, $src:mmixSrc) =>
      floatConvertStmt ``FloatConvertOp.sflotu dst src
  | `(mmixStmt| FIX $dst:mmixReg, $src:mmixReg) =>
      floatUnaryStmt ``FloatUnaryOp.fix dst src
  | `(mmixStmt| FIXU $dst:mmixReg, $src:mmixReg) =>
      floatUnaryStmt ``FloatUnaryOp.fixu dst src
  | `(mmixStmt| FADD $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatBinaryStmt ``FloatBinaryOp.fadd dst lhs rhs
  | `(mmixStmt| FSUB $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatBinaryStmt ``FloatBinaryOp.fsub dst lhs rhs
  | `(mmixStmt| FMUL $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatBinaryStmt ``FloatBinaryOp.fmul dst lhs rhs
  | `(mmixStmt| FDIV $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatBinaryStmt ``FloatBinaryOp.fdiv dst lhs rhs
  | `(mmixStmt| FREM $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatBinaryStmt ``FloatBinaryOp.frem dst lhs rhs
  | `(mmixStmt| FSQRT $dst:mmixReg, $src:mmixReg) =>
      floatUnaryStmt ``FloatUnaryOp.fsqrt dst src
  | `(mmixStmt| FINT $dst:mmixReg, $src:mmixReg) =>
      floatUnaryStmt ``FloatUnaryOp.fint dst src
  | `(mmixStmt| FCMP $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatCompareStmt ``FloatCompareOp.fcmp dst lhs rhs
  | `(mmixStmt| FEQL $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatCompareStmt ``FloatCompareOp.feql dst lhs rhs
  | `(mmixStmt| FUN $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatCompareStmt ``FloatCompareOp.fun dst lhs rhs
  | `(mmixStmt| FCMPE $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatCompareStmt ``FloatCompareOp.fcmpe dst lhs rhs
  | `(mmixStmt| FEQLE $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatCompareStmt ``FloatCompareOp.feqle dst lhs rhs
  | `(mmixStmt| FUNE $dst:mmixReg, $lhs:mmixReg, $rhs:mmixReg) =>
      floatCompareStmt ``FloatCompareOp.fune dst lhs rhs
  | `(mmixStmt| MUL $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      mulDivStmt false false dst lhs rhs
  | `(mmixStmt| MULU $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      mulDivStmt true false dst lhs rhs
  | `(mmixStmt| DIV $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      mulDivStmt false true dst lhs rhs
  | `(mmixStmt| DIVU $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      mulDivStmt true true dst lhs rhs
  | `(mmixStmt| ADDU2 $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.addu2 dst lhs rhs
  | `(mmixStmt| ADDU4 $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.addu4 dst lhs rhs
  | `(mmixStmt| ADDU8 $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.addu8 dst lhs rhs
  | `(mmixStmt| ADDU16 $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.addu16 dst lhs rhs
  | `(mmixStmt| LDA $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.addu dst lhs rhs
  | `(mmixStmt| SUB $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.sub dst lhs rhs
  | `(mmixStmt| SUBU $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.subu dst lhs rhs
  | `(mmixStmt| NEG $dst:mmixReg, $imm:num, $rhs:mmixSrc) =>
      negStmt false dst imm rhs
  | `(mmixStmt| NEGU $dst:mmixReg, $imm:num, $rhs:mmixSrc) =>
      negStmt true dst imm rhs
  | `(mmixStmt| OR $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.or dst lhs rhs
  | `(mmixStmt| ORN $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.orn dst lhs rhs
  | `(mmixStmt| NOR $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.nor dst lhs rhs
  | `(mmixStmt| AND $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.and dst lhs rhs
  | `(mmixStmt| ANDN $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.andn dst lhs rhs
  | `(mmixStmt| NAND $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.nand dst lhs rhs
  | `(mmixStmt| XOR $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.xor dst lhs rhs
  | `(mmixStmt| NXOR $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.nxor dst lhs rhs
  | `(mmixStmt| SL $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.sl dst lhs rhs
  | `(mmixStmt| SLU $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.slu dst lhs rhs
  | `(mmixStmt| SR $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.sr dst lhs rhs
  | `(mmixStmt| SRU $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.sru dst lhs rhs
  | `(mmixStmt| CMP $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.cmp dst lhs rhs
  | `(mmixStmt| CMPU $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      binaryStmt ``BinaryOp.cmpu dst lhs rhs
  | `(mmixStmt| CSN $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt false ``BranchCondition.negative dst reg src
  | `(mmixStmt| CSZ $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt false ``BranchCondition.zero dst reg src
  | `(mmixStmt| CSP $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt false ``BranchCondition.positive dst reg src
  | `(mmixStmt| CSOD $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt false ``BranchCondition.odd dst reg src
  | `(mmixStmt| CSNN $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt false ``BranchCondition.nonnegative dst reg src
  | `(mmixStmt| CSNZ $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt false ``BranchCondition.nonzero dst reg src
  | `(mmixStmt| CSNP $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt false ``BranchCondition.nonpositive dst reg src
  | `(mmixStmt| CSEV $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt false ``BranchCondition.even dst reg src
  | `(mmixStmt| ZSN $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt true ``BranchCondition.negative dst reg src
  | `(mmixStmt| ZSZ $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt true ``BranchCondition.zero dst reg src
  | `(mmixStmt| ZSP $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt true ``BranchCondition.positive dst reg src
  | `(mmixStmt| ZSOD $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt true ``BranchCondition.odd dst reg src
  | `(mmixStmt| ZSNN $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt true ``BranchCondition.nonnegative dst reg src
  | `(mmixStmt| ZSNZ $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt true ``BranchCondition.nonzero dst reg src
  | `(mmixStmt| ZSNP $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt true ``BranchCondition.nonpositive dst reg src
  | `(mmixStmt| ZSEV $dst:mmixReg, $reg:mmixReg, $src:mmixSrc) =>
      conditionalSetStmt true ``BranchCondition.even dst reg src
  | `(mmixStmt| BDIF $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      byteDiffStmt .byte dst lhs rhs
  | `(mmixStmt| WDIF $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      byteDiffStmt .wyde dst lhs rhs
  | `(mmixStmt| TDIF $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      byteDiffStmt .tetra dst lhs rhs
  | `(mmixStmt| ODIF $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      byteDiffStmt .octa dst lhs rhs
  | `(mmixStmt| MUX $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      simpleTernaryStmt ``Instruction.mux dst lhs rhs
  | `(mmixStmt| SADD $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      simpleTernaryStmt ``Instruction.sadd dst lhs rhs
  | `(mmixStmt| MOR $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      matrixStmt ``MatrixOp.mor dst lhs rhs
  | `(mmixStmt| MXOR $dst:mmixReg, $lhs:mmixReg, $rhs:mmixSrc) =>
      matrixStmt ``MatrixOp.mxor dst lhs rhs
  | `(mmixStmt| LDB $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      loadTerm true .byte dst base offset
  | `(mmixStmt| LDBU $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      loadTerm false .byte dst base offset
  | `(mmixStmt| LDSF $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let dst ← regTerm dst
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.loadShortFloat $dst $base $offset))
  | `(mmixStmt| LDHT $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let dst ← regTerm dst
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.loadHighTetra $dst $base $offset))
  | `(mmixStmt| CSWAP $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let dst ← regTerm dst
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.compareSwap $dst $base $offset))
  | `(mmixStmt| LDUNC $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let dst ← regTerm dst
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.uncachedLoad $dst $base $offset))
  | `(mmixStmt| LDVTS $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let x ← regTerm dst
      hintStmt ``HintOp.ldvts x base offset
  | `(mmixStmt| PRELD $x:num, $base:mmixReg, $offset:mmixSrc) => do
      hintStmt ``HintOp.preld (← `(byteLit $(quote x.getNat))) base offset
  | `(mmixStmt| PREGO $x:num, $base:mmixReg, $offset:mmixSrc) => do
      hintStmt ``HintOp.prego (← `(byteLit $(quote x.getNat))) base offset
  | `(mmixStmt| LDW $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      loadTerm true .wyde dst base offset
  | `(mmixStmt| LDWU $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      loadTerm false .wyde dst base offset
  | `(mmixStmt| LDT $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      loadTerm true .tetra dst base offset
  | `(mmixStmt| LDTU $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      loadTerm false .tetra dst base offset
  | `(mmixStmt| LDO $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      loadTerm true .octa dst base offset
  | `(mmixStmt| LDOU $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      loadTerm false .octa dst base offset
  | `(mmixStmt| STB $src:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      storeTerm true .byte src base offset
  | `(mmixStmt| STBU $src:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      storeTerm false .byte src base offset
  | `(mmixStmt| STSF $src:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let src ← regTerm src
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.storeShortFloat $src $base $offset))
  | `(mmixStmt| STHT $src:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let src ← regTerm src
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.storeHighTetra $src $base $offset))
  | `(mmixStmt| STCO $x:num, $base:mmixReg, $offset:mmixSrc) => do
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.storeConstantOcta (byteLit $(quote x.getNat)) $base $offset))
  | `(mmixStmt| STUNC $src:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let src ← regTerm src
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.uncachedStore $src $base $offset))
  | `(mmixStmt| SYNCD $x:num, $base:mmixReg, $offset:mmixSrc) => do
      hintStmt ``HintOp.syncd (← `(byteLit $(quote x.getNat))) base offset
  | `(mmixStmt| PREST $x:num, $base:mmixReg, $offset:mmixSrc) => do
      hintStmt ``HintOp.prest (← `(byteLit $(quote x.getNat))) base offset
  | `(mmixStmt| SYNCID $x:num, $base:mmixReg, $offset:mmixSrc) => do
      hintStmt ``HintOp.syncid (← `(byteLit $(quote x.getNat))) base offset
  | `(mmixStmt| STW $src:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      storeTerm true .wyde src base offset
  | `(mmixStmt| STWU $src:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      storeTerm false .wyde src base offset
  | `(mmixStmt| STT $src:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      storeTerm true .tetra src base offset
  | `(mmixStmt| STTU $src:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      storeTerm false .tetra src base offset
  | `(mmixStmt| STO $src:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      storeTerm true .octa src base offset
  | `(mmixStmt| STOU $src:mmixReg, $base:mmixReg, $offset:mmixSrc) =>
      storeTerm false .octa src base offset
  | `(mmixStmt| GET $dst:mmixReg, $src:mmixSpecReg) => do
      let dst ← regTerm dst
      let src ← specRegTerm src
      instructionProgram (← `(Instruction.get $dst $src))
  | `(mmixStmt| PUT $dst:mmixSpecReg, $src:mmixSrc) => do
      let dst ← specRegTerm dst
      let src ← srcTerm src
      instructionProgram (← `(Instruction.put $dst $src))
  | `(mmixStmt| GETA $dst:mmixReg, $target:mmixTarget) => do
      let dst ← regTerm dst
      let target ← targetTerm target
      instructionProgram (← `(Instruction.geta $dst $target))
  | `(mmixStmt| JMP $target:mmixTarget) => do
      let target ← targetTerm target
      instructionProgram (← `(Instruction.jmp $target))
  | `(mmixStmt| GO $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let dst ← regTerm dst
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.go $dst $base $offset))
  | `(mmixStmt| PUSHJ $dst:mmixReg, $target:mmixTarget) => do
      let dst ← regTerm dst
      let target ← targetTerm target
      instructionProgram (← `(Instruction.pushj $dst $target))
  | `(mmixStmt| PUSHGO $dst:mmixReg, $base:mmixReg, $offset:mmixSrc) => do
      let dst ← regTerm dst
      let base ← regTerm base
      let offset ← srcTerm offset
      instructionProgram (← `(Instruction.pushgo $dst $base $offset))
  | `(mmixStmt| POP $count:num, $offset:mmixOffset) => do
      let countNat := count.getNat
      let offset ← offsetTerm offset
      instructionProgram (← `(Instruction.pop (byteLit $(quote countNat)) $offset))
  | `(mmixStmt| RESUME $kind:num) => do
      instructionProgram (← `(Instruction.resume (byteLit $(quote kind.getNat))))
  | `(mmixStmt| SAVE $dst:mmixReg, $zero:num) => do
      if zero.getNat != 0 then
        Macro.throwErrorAt zero "SAVE expects a zero second operand"
      let dst ← regTerm dst
      instructionProgram (← `(Instruction.save $dst))
  | `(mmixStmt| UNSAVE $src:mmixReg) => do
      let src ← regTerm src
      instructionProgram (← `(Instruction.unsave $src))
  | `(mmixStmt| SYNC $kind:num) => do
      instructionProgram (← `(Instruction.sync (byteLit $(quote kind.getNat))))
  | `(mmixStmt| TRIP $x:num, $y:num, $z:num) => do
      instructionProgram (← `(Instruction.trap true (byteLit $(quote x.getNat)) (byteLit $(quote y.getNat)) (byteLit $(quote z.getNat))))
  | `(mmixStmt| TRAP $x:num, $y:num, $z:num) => do
      instructionProgram (← `(Instruction.trap false (byteLit $(quote x.getNat)) (byteLit $(quote y.getNat)) (byteLit $(quote z.getNat))))
  | `(mmixStmt| BN $reg:mmixReg, $target:mmixTarget) =>
      branchStmt false ``BranchCondition.negative reg target
  | `(mmixStmt| BZ $reg:mmixReg, $target:mmixTarget) =>
      branchStmt false ``BranchCondition.zero reg target
  | `(mmixStmt| BP $reg:mmixReg, $target:mmixTarget) =>
      branchStmt false ``BranchCondition.positive reg target
  | `(mmixStmt| BOD $reg:mmixReg, $target:mmixTarget) =>
      branchStmt false ``BranchCondition.odd reg target
  | `(mmixStmt| BNN $reg:mmixReg, $target:mmixTarget) =>
      branchStmt false ``BranchCondition.nonnegative reg target
  | `(mmixStmt| BNZ $reg:mmixReg, $target:mmixTarget) =>
      branchStmt false ``BranchCondition.nonzero reg target
  | `(mmixStmt| BNP $reg:mmixReg, $target:mmixTarget) =>
      branchStmt false ``BranchCondition.nonpositive reg target
  | `(mmixStmt| BEV $reg:mmixReg, $target:mmixTarget) =>
      branchStmt false ``BranchCondition.even reg target
  | `(mmixStmt| PBN $reg:mmixReg, $target:mmixTarget) =>
      branchStmt true ``BranchCondition.negative reg target
  | `(mmixStmt| PBZ $reg:mmixReg, $target:mmixTarget) =>
      branchStmt true ``BranchCondition.zero reg target
  | `(mmixStmt| PBP $reg:mmixReg, $target:mmixTarget) =>
      branchStmt true ``BranchCondition.positive reg target
  | `(mmixStmt| PBOD $reg:mmixReg, $target:mmixTarget) =>
      branchStmt true ``BranchCondition.odd reg target
  | `(mmixStmt| PBNN $reg:mmixReg, $target:mmixTarget) =>
      branchStmt true ``BranchCondition.nonnegative reg target
  | `(mmixStmt| PBNZ $reg:mmixReg, $target:mmixTarget) =>
      branchStmt true ``BranchCondition.nonzero reg target
  | `(mmixStmt| PBNP $reg:mmixReg, $target:mmixTarget) =>
      branchStmt true ``BranchCondition.nonpositive reg target
  | `(mmixStmt| PBEV $reg:mmixReg, $target:mmixTarget) =>
      branchStmt true ``BranchCondition.even reg target
  | `(mmixStmt| SWYM) => do
      instructionProgram (← `(Instruction.swym))
  | stx => Macro.throwErrorAt stx "unsupported MMIX statement"

macro_rules
  | `([mmix| $[$stmts:mmixStmt];* ]) => do
      let stmtTerms ← stmts.mapM stmtTerm
      `(((([$[$stmtTerms],*] : List Program).flatten) : Program))

end KnuthMmix
