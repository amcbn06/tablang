%{
#include <cstdio>
#include <iostream>
#include <string>

int yylex();
void yyerror(const char *message);
extern int yylineno;
extern FILE *yyin;
%}

%define parse.error detailed

%token RECORD TABLE LET FN RUN
%token TYPE_BOOL TYPE_INT TYPE_FLOAT TYPE_STRING
%token LIT_TRUE LIT_FALSE
%token IF ELSE FOREACH IN RETURN
%token AND OR NOT
%token INTO INSERT FROM SELECT UPDATE DELETE WHERE
%token PRINT SHOW

%token ID LIT_INT LIT_FLOAT LIT_STR

%token ARROW ASSIGN EQ NE LE GE

%token LEX_ERROR

%left OR
%left AND
%nonassoc EQ NE
%nonassoc '<' LE '>' GE
%left '+' '-'
%left '*' '/' '%'
%precedence UMINUS NOT '#'

%%

program : globals RUN block
        | RUN block
        ;

globals : global
        | globals global
        ;

global : record_def
       | var_decl
       | fn_def
       ;

record_def : RECORD ID '{' field_decls '}'
           ;

field_decls : field_decl
            | field_decls field_decl
            ;

field_decl : ID ':' prim_type ';'
           | ID ':' prim_type ASSIGN field_default ';'
           ;

field_default : LIT_INT
              | '-' LIT_INT
              | LIT_FLOAT
              | '-' LIT_FLOAT
              | LIT_STR
              | LIT_TRUE
              | LIT_FALSE
              ;

prim_type : TYPE_BOOL
          | TYPE_INT
          | TYPE_FLOAT
          | TYPE_STRING
          ;

type : prim_type
     | ID
     | TABLE '<' ID '>'
     ;

var_decl : LET ID ':' type ';'
         | LET ID ':' type ASSIGN rvalue ';'
         | LET ID ASSIGN rvalue ';'
         ;

fn_def : FN ID '(' ')' ARROW type block
       | FN ID '(' params ')' ARROW type block
       ;

params : param
       | params ',' param
       ;

param : ID ':' type
      ;

block : '{' '}'
      | '{' var_decls '}'
      | '{' statements '}'
      | '{' var_decls statements '}'
      ;

var_decls : var_decl
          | var_decls var_decl
          ;

statements : statement
           | statements statement
           ;

statement : assign_statement
          | core_statement
          | table_statement
          ;

assign_statement : lvalue ASSIGN rvalue ';'
                 ;

rvalue : expr
       | select_query
       ;

from_head : FROM ID
          ;

select_query : from_head SELECT id_list where_opt
             ;

where_opt : %empty
          | WHERE expr
          ;

id_list : ID
        | id_list ',' ID
        ;

table_statement : INTO ID INSERT insert_items ';'
                | from_head UPDATE set_items where_opt ';'
                | from_head DELETE where_opt ';'
                | select_query ';'
                ;

insert_items : insert_item
             | insert_items ',' insert_item
             ;

insert_item : expr
            | '{' '}'
            | '{' field_inits '}'
            ;

set_items : set_item
          | set_items ',' set_item
          ;

set_item : ID '=' expr
         ;

core_statement : IF '(' expr ')' statement_block
               | IF '(' expr ')' statement_block ELSE statement_block
               | FOREACH '(' ID IN ID ')' statement_block
               | ID '(' ')' ';'
               | ID '(' args ')' ';'
               | PRINT '(' expr ')' ';'
               | SHOW '(' expr ')' ';'
               | RETURN expr ';'
               ;

statement_block : '{' '}'
                | '{' statements '}'
                ;

args : expr
     | args ',' expr
     ;

lvalue : ID
       | ID '.' ID
       ;

field_inits : field_init
            | field_inits ',' field_init
            ;

field_init : ID ':' expr
           ;

expr : LIT_INT
     | LIT_FLOAT
     | LIT_STR
     | LIT_TRUE
     | LIT_FALSE
     | lvalue
     | ID '(' ')'
     | ID '(' args ')'
     | ID '{' '}'
     | ID '{' field_inits '}'
     | TABLE '<' ID '>' '{' '}'
     | '(' expr ')'
     | '-' expr %prec UMINUS
     | NOT expr
     | '#' expr
     | expr '*' expr
     | expr '/' expr
     | expr '%' expr
     | expr '+' expr
     | expr '-' expr
     | expr '<' expr
     | expr LE expr
     | expr '>' expr
     | expr GE expr
     | expr EQ expr
     | expr NE expr
     | expr AND expr
     | expr OR expr
     ;

%%

void yyerror(const char* message) {
    std::string text = message;
    const std::string prefix = "syntax error";
    text.insert(prefix.size(), " at line " + std::to_string(yylineno));
    std::cerr << text << std::endl;
}

int main(int argc, char **argv) {
    if (argc != 2) {
        std::cerr << "usage: tablang file.tl" << std::endl;
        return 1;
    }
    const char *path = argv[1];
    yyin = std::fopen(path, "r");
    if (yyin == nullptr) {
        std::cerr << "cannot open " << path << std::endl;
        return 1;
    }
    int result = yyparse();
    std::fclose(yyin);
    return result != 0;
}
