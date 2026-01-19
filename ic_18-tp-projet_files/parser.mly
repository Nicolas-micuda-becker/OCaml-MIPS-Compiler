%{
  open Ast.Syntax
%}

%token <int> Lint
%token Lend
%token <bool> Lbool
%token <string> Lstr
%token <string> Lident
%token Lpar Rpar Lcomma
%token Lplus Lminus Lmul Ldiv Lmod
%token Land Lor Lnot
%token Llet Leq Lsc
%token Lbrace Rbrace
%token Lif Lelse Lwhile
%token Ldef Lreturn

%start prog

%type <Ast.Syntax.prog> prog

%left Lor
%left Land
%left Lplus Lminus
%left Lmul Ldiv Lmod
%nonassoc Lnot

%%

prog:
| defs Lend { $1 }
;

defs:
| { [] }
| def defs { $1 :: $2 }
;

def:
| Ldef Lident Lpar params Rpar Lbrace block Rbrace {
    Func { name = $2 ; params = $4 ; body = $7 ; pos = Parsing.rhs_start_pos 1 }
  }
;

params:
| { [] }
| Lident { [$1] }
| Lident Lcomma params { $1 :: $3 }
;

block:
| { [] }
| instr block { $1 :: $2 }
;

instr:
| Llet Lident Leq expr Lsc {
    Decl { var = $2 ; expr = $4 ; pos = Parsing.rhs_start_pos 1 }
  }
| Lident Leq expr Lsc {
    Assign { var = $1 ; expr = $3 ; pos = Parsing.rhs_start_pos 1 }
  }
| Lif Lpar expr Rpar Lbrace block Rbrace Lelse Lbrace block Rbrace {
    Cond { cond = $3 ; then_b = $6 ; else_b = $10 ; pos = Parsing.rhs_start_pos 1 }
  }
| Lwhile Lpar expr Rpar Lbrace block Rbrace {
    Loop { cond = $3 ; body = $6 ; pos = Parsing.rhs_start_pos 1 }
  }
| Lreturn expr Lsc {
    Return { expr = $2 ; pos = Parsing.rhs_start_pos 1 }
  }
| expr Lsc {
    Expr { expr = $1 ; pos = Parsing.rhs_start_pos 1 }
  }
;

expr:
| Lint {
    Int { value = $1 ; pos = Parsing.rhs_start_pos 1 }
  }
| Lbool {
    Bool { value = $1 ; pos = Parsing.rhs_start_pos 1 }
  }
| Lstr {
    Str { value = $1 ; pos = Parsing.rhs_start_pos 1 }
  }
| Lident {
    Var { name = $1 ; pos = Parsing.rhs_start_pos 1 }
  }
| Lident Lpar args Rpar {
    Call { func = $1 ; args = $3 ; pos = Parsing.rhs_start_pos 1 }
  }
| Lpar expr Rpar {
    $2
  }
| expr Lplus expr {
    Call { func = "_add" ; args = [$1; $3] ; pos = Parsing.rhs_start_pos 2 }
  }
| expr Lminus expr {
    Call { func = "_sub" ; args = [$1; $3] ; pos = Parsing.rhs_start_pos 2 }
  }
| expr Lmul expr {
    Call { func = "_mul" ; args = [$1; $3] ; pos = Parsing.rhs_start_pos 2 }
  }
| expr Ldiv expr {
    Call { func = "_div" ; args = [$1; $3] ; pos = Parsing.rhs_start_pos 2 }
  }
| expr Lmod expr {
    Call { func = "_mod" ; args = [$1; $3] ; pos = Parsing.rhs_start_pos 2 }
  }
| expr Land expr {
    Call { func = "_and" ; args = [$1; $3] ; pos = Parsing.rhs_start_pos 2 }
  }
| expr Lor expr {
    Call { func = "_or" ; args = [$1; $3] ; pos = Parsing.rhs_start_pos 2 }
  }
| Lnot expr {
    Call { func = "_not" ; args = [$2] ; pos = Parsing.rhs_start_pos 1 }
  }
;

args:
| { [] }
| expr { [$1] }
| expr Lcomma args { $1 :: $3 }
;
