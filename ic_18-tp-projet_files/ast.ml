module Syntax = struct
  type ident = string
  
  type expr =
    | Int of { value: int
             ; pos: Lexing.position }
    | Bool of { value: bool
              ; pos: Lexing.position }
    | Str of { value: string
             ; pos: Lexing.position }
    | Var of { name: ident
             ; pos: Lexing.position }
    | Call of { func: ident
              ; args: expr list
              ; pos: Lexing.position }
  
  type instr =
    | Decl of { var: ident
              ; expr: expr
              ; pos: Lexing.position }
    | Assign of { var: ident
                ; expr: expr
                ; pos: Lexing.position }
    | Return of { expr: expr
                ; pos: Lexing.position }
    | Cond of { cond: expr
              ; then_b: block
              ; else_b: block
              ; pos: Lexing.position }
    | Loop of { cond: expr
              ; body: block
              ; pos: Lexing.position }
    | Expr of { expr: expr
              ; pos: Lexing.position }
  
  and block = instr list
  
  type def =
    | Func of { name: ident
              ; params: ident list
              ; body: block
              ; pos: Lexing.position }
  
  type prog = def list
end

module V1 = struct
  type value =
    | Bool of bool
    | Int  of int
    | Str  of string
end

module V2 = struct
  type value =
    | Bool of bool
    | Int  of int
    | Data of string
end

module type Parameters = sig
  type value
end

module IR (P : Parameters) = struct
  type ident = string
  
  type expr = 
    | Value of P.value
    | Var of ident
    | Call of ident * expr list
  
  type instr =
    | Decl of ident * expr
    | Assign of ident * expr
    | Return of expr
    | Cond of expr * block * block
    | Loop of expr * block
    | Expr of expr
  
  and block = instr list
  
  type def =
    | Func of ident * ident list * block
  
  type prog = def list
end

module IR1 = IR(V1)
module IR2 = IR(V2)
