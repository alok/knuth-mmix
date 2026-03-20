import KnuthMmix.Instruction

namespace KnuthMmix

/-- A compact executable MMIX model with local/global register semantics and a hidden register
stack. It still omits larger subsystems such as trips, traps, floating point, and the full
operating environment. -/
structure Machine where
  locals : Array Octa := #[]
  globals : Register → Octa := fun _ => 0
  registerStack : Array Octa := #[]
  special : SpecialRegister → Octa := fun _ => 0
  globalThreshold : Nat := 32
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

private def setGlobal (globals : Register → Octa) (register : Register) (value : Octa) :
    Register → Octa :=
  fun r => if r = register then value else globals r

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
  | .rO | .rS =>
      machine
  | _ =>
      { machine with special := fun r => if r = register then value else machine.special r }

def evalSource (machine : Machine) : Source → Octa
  | .reg register => machine.readReg register
  | .imm value => zeroExtendByte value

def nextPc (machine : Machine) : Address := machine.pc + 4

private def alignedInstructionTarget (addr : Address) : Address :=
  alignDown addr 4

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
