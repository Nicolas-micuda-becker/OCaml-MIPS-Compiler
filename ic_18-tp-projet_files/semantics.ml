open Ast
open Ast.IR1

exception Error of string * Lexing.position

let rec analyze_expr expr env =
  match expr with
  | Syntax.Int n  -> Value (V1.Int n.value)
  | Syntax.Bool b -> Value (V1.Bool b.value)
  | Syntax.Str s  -> Value (V1.Str s.value)
  | Syntax.Var v  -> 
      if List.mem v.name env then
        Var v.name
      else
        raise (Error ("unbound variable: " ^ v.name, v.pos))
  | Syntax.Call c ->
      let args = List.map (fun arg -> analyze_expr arg env) c.args in
      Call (c.func, args)

let rec analyze_instr instr env =
  match instr with
  | Syntax.Decl d ->
      let expr = analyze_expr d.expr env in
      let new_env = d.var :: env in
      (Decl (d.var, expr), new_env)
  | Syntax.Assign a ->
      if not (List.mem a.var env) then
        raise (Error ("unbound variable: " ^ a.var, a.pos));
      let expr = analyze_expr a.expr env in
      (Assign (a.var, expr), env)
  | Syntax.Return r ->
      let expr = analyze_expr r.expr env in
      (Return expr, env)
  | Syntax.Cond c ->
      let cond = analyze_expr c.cond env in
      let (tb, _) = analyze_block c.then_b env in
      let (eb, _) = analyze_block c.else_b env in
      (Cond (cond, tb, eb), env)
  | Syntax.Loop l ->
      let cond = analyze_expr l.cond env in
      let (body, _) = analyze_block l.body env in
      (Loop (cond, body), env)
  | Syntax.Expr e ->
      let expr = analyze_expr e.expr env in
      (Expr expr, env)

and analyze_block block env =
  match block with
  | [] -> ([], env)
  | instr :: rest ->
      let (ai, new_env) = analyze_instr instr env in
      let (ar, final_env) = analyze_block rest new_env in
      (ai :: ar, final_env)

let analyze_def (Syntax.Func f) =
  let (body, _) = analyze_block f.body f.params in
  IR1.Func (f.name, f.params, body)

let analyze_prog defs =
  List.map analyze_def defs

let analyze parsed =
  analyze_prog parsed
