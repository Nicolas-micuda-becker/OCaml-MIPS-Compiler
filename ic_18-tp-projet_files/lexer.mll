{
  open Parser

  exception Error of char
}

let alpha = ['a'-'z' 'A'-'Z' '_']
let num = ['0'-'9']
let ident = alpha (alpha | num | '_')*

rule token = parse
| eof             { Lend }
| [ ' ' '\t' ]    { token lexbuf }
| '\n'            { Lexing.new_line lexbuf; token lexbuf }
| '0'             { Lbool false }
| '1'             { Lbool true }
| '"' ([^ '"']* as s) '"' { Lstr s }
| '('             { Lpar }
| ')'             { Rpar }
| ','             { Lcomma }
| '+'             { Lplus }
| '-'             { Lminus }
| '*'             { Lmul }
| '/'             { Ldiv }
| '%'             { Lmod }
| '&'             { Land }
| '|'             { Lor }
| '!'             { Lnot }
| '='             { Leq }
| ';'             { Lsc }
| '{'             { Lbrace }
| '}'             { Rbrace }
| "let"           { Llet }
| "if"            { Lif }
| "else"          { Lelse }
| "while"         { Lwhile }
| "def"           { Ldef }
| "return"        { Lreturn }
| ident as id     { Lident id }
| num+ as n       { Lint (int_of_string n) }
| _ as c          { raise (Error c) }
