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

%%

program : RUN '{' '}'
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
