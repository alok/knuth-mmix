import KnuthMmix.Instruction

namespace KnuthMmix

/-- A deliberately compact executable MMIX model. It treats `$0`..`$255` as a flat register file
instead of modeling Knuth's local-register stack discipline. -/
structure Machine where
  registers : Register → Octa := fun _ => 0
  special : SpecialRegister → Octa := fun _ => 0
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

def readReg (machine : Machine) (register : Register) : Octa :=
  machine.registers register

def writeReg (machine : Machine) (register : Register) (value : Octa) : Machine :=
  { machine with registers := fun r => if r = register then value else machine.registers r }

def readSpecial (machine : Machine) (register : SpecialRegister) : Octa :=
  machine.special register

def writeSpecial (machine : Machine) (register : SpecialRegister) (value : Octa) : Machine :=
  { machine with special := fun r => if r = register then value else machine.special r }

def evalSource (machine : Machine) : Source → Octa
  | .reg register => machine.readReg register
  | .imm value => zeroExtendByte value

def nextPc (machine : Machine) : Address := machine.pc + 4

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
            pure { (machine.writeReg dst value) with pc := fallthrough }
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
            let pc := machine.readReg base + machine.evalSource offset
            pure { (machine.writeReg dst fallthrough) with pc }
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
