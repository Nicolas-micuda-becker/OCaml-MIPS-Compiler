open Ast

module Env = Map.Make(String)

let simplify prog =
  let counter = ref 0 in
  let env = ref Env.empty in
  
  let ccs_value v =
    match v with
    | V1.Bool b -> V2.Bool b
    | V1.Int n  -> V2.Int n
    | V1.Str s  ->
       match Env.find_opt s !env with
       | Some l -> V2.Data l
       | None -> 
          incr counter ;
          let l = Printf.sprintf "str%d" !counter in 
          env := Env.add s l !env;
          V2.Data l
  in
  
  let rec ccs_expr = function
    | IR1.Value v -> IR2.Value (ccs_value v)
    | IR1.Var v -> IR2.Var v
    | IR1.Call (f, args) ->
       IR2.Call (f, List.map ccs_expr args)
  in
  
  let rec ccs_instr = function
    | IR1.Decl (v, e) -> IR2.Decl (v, ccs_expr e)
    | IR1.Assign (v, e) -> IR2.Assign (v, ccs_expr e)
    | IR1.Return e -> IR2.Return (ccs_expr e)
    | IR1.Cond (cond, then_b, else_b) ->
       IR2.Cond (ccs_expr cond, List.map ccs_instr then_b, List.map ccs_instr else_b)
    | IR1.Loop (cond, body) ->
       IR2.Loop (ccs_expr cond, List.map ccs_instr body)
    | IR1.Expr e -> IR2.Expr (ccs_expr e)
  in
  
  let ccs_def (IR1.Func (name, params, body)) =
    IR2.Func (name, params, List.map ccs_instr body)
  in
  
  let prog2 = List.map ccs_def prog in
  let data = List.map (fun (s, l) -> (l, s)) (Env.bindings !env) in
  prog2, data

