open Ast.IR2
open Ast.V2
open Mips

module Env = Map.Make(String)

type cinfo = { code: Mips.instr list
             ; env: Mips.loc Env.t
             ; fpo: int
             ; counter: int
             ; return: string }

let compile_value v =
  match v with
  | Bool b -> [ Li (V0, if b then 1 else 0) ]
  | Int n  -> [ Li (V0, n) ]
  | Data l -> [ La (V0, Lbl l) ]

let rec compile_expr e env =
  match e with
  | Value v -> compile_value v
  | Var v   -> [ Lw (V0, Env.find v env) ]
  | Call (f, args) ->
      let ca = List.rev_map (fun a ->
                   compile_expr a env
                   @ [ Addi (SP, SP, -4)
                     ; Sw (V0, Mem (SP, 0)) ])
                 args in
      List.flatten ca
      @ [ Jal f
        ; Addi (SP, SP, 4 * (List.length args)) ]

let rec compile_instr i info =
  match i with
  | Decl (v, e) ->
      let new_fpo = info.fpo + 4 in
      { info with
        code = info.code @ compile_expr e info.env
               @ [ Sw (V0, Mem (FP, -info.fpo)) ]
      ; env = Env.add v (Mem (FP, -info.fpo)) info.env
      ; fpo = new_fpo }
  | Assign (v, e) ->
      { info with
        code = info.code @ compile_expr e info.env
               @ [ Sw (V0, Env.find v info.env) ] }
  | Return e ->
      { info with
        code = info.code @ compile_expr e info.env
               @ [ J info.return ] }
  | Cond (c, t, el) ->
      let uniq = string_of_int info.counter in
      let ct = compile_block t { info with code = []; counter = info.counter + 1 } in
      let ce = compile_block el { info with code = []; counter = ct.counter + 1 } in
      { info with
        code = info.code
               @ compile_expr c info.env
               @ [ Beqz (V0, "else" ^ uniq) ]
               @ ct.code
               @ [ J ("endif" ^ uniq)
                 ; Label ("else" ^ uniq) ]
               @ ce.code
               @ [ Label ("endif" ^ uniq) ]
      ; counter = ce.counter }
  | Loop (c, body) ->
      let uniq = string_of_int info.counter in
      let cbody = compile_block body { info with code = []; counter = info.counter + 1 } in
      { info with
        code = info.code
               @ [ Label ("loop" ^ uniq) ]
               @ compile_expr c info.env
               @ [ Beqz (V0, "endloop" ^ uniq) ]
               @ cbody.code
               @ [ J ("loop" ^ uniq)
                 ; Label ("endloop" ^ uniq) ]
      ; counter = cbody.counter }
  | Expr e ->
      { info with
        code = info.code @ compile_expr e info.env }

and compile_block b info =
  match b with
  | [] -> info
  | i :: r ->
      compile_block r (compile_instr i info)

let compile_def (Func (name, args, b)) counter =
  let cb = compile_block b
             { code = []
             ; env =  List.fold_left
                        (fun e (i, a) -> Env.add a (Mem (FP, 4 * i)) e)
                        Env.empty (List.mapi (fun i a -> i + 1, a) args)
             ; fpo = 8
             ; counter = counter + 1
             ; return = "ret" ^ (string_of_int counter) }
  in
  if name = "main" then
    cb.counter,
    []
    @ [ Label "main"
      ; Li (SP, 0x10010000)
      ; Addi (SP, SP, -cb.fpo)
      ; Sw (RA, Mem (SP, cb.fpo - 4))
      ; Sw (FP, Mem (SP, cb.fpo - 8))
      ; Addi (FP, SP, cb.fpo - 4) ]
    @ cb.code
    @ [ Label cb.return
      ; Li (V0, 10)
      ; Syscall ]
  else
    cb.counter,
    []
    @ [ Label name
      ; Addi (SP, SP, -cb.fpo)
      ; Sw (RA, Mem (SP, cb.fpo - 4))
      ; Sw (FP, Mem (SP, cb.fpo - 8))
      ; Addi (FP, SP, cb.fpo - 4) ]
    @ cb.code
    @ [ Label cb.return
      ; Addi (SP, SP, cb.fpo)
      ; Lw (RA, Mem (FP, 0))
      ; Lw (FP, Mem (FP, -4))
      ; Jr (RA) ]

let rec compile_prog p counter =
  match p with
  | [] -> []
  | d :: r ->
      let new_counter, cd = compile_def d counter in
      cd @ (compile_prog r new_counter)

let compile (code, data) =
  let rec find_main = function
    | [] -> []
    | (Func (name, _, _) as f) :: r -> if name = "main" then [f] else find_main r
  in
  let rec remove_main = function
    | [] -> []
    | (Func (name, _, _) as f) :: r -> if name = "main" then remove_main r else f :: remove_main r
  in
  let main_first = find_main code @ remove_main code in
  { text = Baselib.builtins @ compile_prog main_first 0
  ; data = List.map (fun (l, s) -> (l, Asciiz s)) data }

