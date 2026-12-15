%{
#include "tablang.tab.h"
%}
%option noyywrap yylineno nounput noinput
%x COMMENT

%%

"//"[^\n]*          ;
"/*"                { BEGIN(COMMENT); }
<COMMENT>"*/"       { BEGIN(INITIAL); }
<COMMENT>.|\n       ;
<COMMENT><<EOF>>    { BEGIN(INITIAL); return LEX_ERROR; }

"record"   { return RECORD; }
"Table"    { return TABLE; }
"let"      { return LET; }
"fn"       { return FN; }
"run"      { return RUN; }

"bool"     { return TYPE_BOOL; }
"int"      { return TYPE_INT; }
"float"    { return TYPE_FLOAT; }
"string"   { return TYPE_STRING; }

"true"     { return LIT_TRUE; }
"false"    { return LIT_FALSE; }

"if"       { return IF; }
"else"     { return ELSE; }
"foreach"  { return FOREACH; }
"in"       { return IN; }
"return"   { return RETURN; }

"and"      { return AND; }
"or"       { return OR; }
"not"      { return NOT; }

"into"     { return INTO; }
"insert"   { return INSERT; }
"from"     { return FROM; }
"select"   { return SELECT; }
"update"   { return UPDATE; }
"delete"   { return DELETE; }
"where"    { return WHERE; }

"Print"    { return PRINT; }
"Show"     { return SHOW; }

"->"       { return ARROW; }
":="       { return ASSIGN; }
"=="       { return EQ; }
"!="       { return NE; }
"<="       { return LE; }
">="       { return GE; }

[A-Za-z_][A-Za-z0-9_]*                  { return ID; }
(0|[1-9][0-9]*)"."[0-9]+                { return LIT_FLOAT; }
0|[1-9][0-9]*                           { return LIT_INT; }
\"([^"\\\n]|\\["\\nrt])*\"              { return LIT_STR; }

[ \t\r\n]+  ;
.           { return yytext[0]; }
