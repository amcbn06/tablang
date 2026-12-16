# TabLang Language Reference

TabLang (`.tl`) is a statically typed, relational scripting language built for defining record schemas, manipulating in-memory tables, and running structured queries alongside imperative control flow.

---

## 1. Lexical Structure

### 1.1 Comments
TabLang supports single-line and multi-line comments anywhere whitespace is permitted:

- **Single-line comment:** starts with `//` and extends to the end of the line.
- **Block comment:** starts with `/*` and ends at the first `*/` (non-nesting; may span multiple lines; an unclosed `/*` at end-of-file is a lexical/syntax error).

```text
// Single-line comment
/* Multi-line
   block comment */
```

### 1.2 Identifiers
Identifiers start with an ASCII letter or underscore, followed by zero or more ASCII letters, digits, or underscores:

```text
[A-Za-z_][A-Za-z0-9_]*
```

Identifiers are case-sensitive.

### 1.3 Reserved Keywords

| Category | Keywords |
| --- | --- |
| Declarations & Structure | `record`, `Table`, `let`, `fn`, `run` |
| Fundamental Types | `bool`, `int`, `float`, `string` |
| Literals | `true`, `false` |
| Control Flow | `if`, `else`, `foreach`, `in`, `return` |
| Logical Operators | `and`, `or`, `not` |
| Relational Queries | `into`, `insert`, `from`, `select`, `update`, `delete`, `where` |
| Built-in Statements | `Print`, `Show` |

### 1.4 Punctuation & Operators

- **Binding & Assignment:** `:` (type annotation / field initializer), `:=` (value initialization and assignment), `=` (column update inside `update` clauses only), `->` (function return type)
- **Arithmetic:** `+`, `-`, `*`, `/`, `%`
- **Comparison:** `==`, `!=`, `<`, `<=`, `>`, `>=`
- **Table Operators:** `#` (unary row count)
- **Delimiters:** `{`, `}`, `(`, `)`, `<`, `>`, `,`, `;`, `.`

---

## 2. Program Structure

A TabLang program consists of zero or more **global items** (`record` definitions, global `let` variable declarations, and `fn` definitions, in any order) followed by **exactly one** `run { ... }` entry block at the end of the file.

```text
record Student {
    name: string;
    age: int := 18;
    grade: float := 5.0;
}

let students: Table<Student>;

fn passed(g: float) -> bool {
    return g >= 5.0;
}

run {
    into students insert {name: "Ana", grade: 9.5};
    Show(students);
}
```

### Structural Constraints
1. **Exactly one `run` block:** Programs without `run { ... }` or with multiple `run` blocks are rejected at parse time.
2. **Global-only `record` and `fn`:** Record schemas and functions may only be declared at global scope. Nesting a `record` or `fn` inside a function or inside `run` is a syntax error.
3. **Declarations-first blocks:** Inside any `fn` body or `run` block, all `let` declarations must appear in a single contiguous section at the top of the block, before the first statement. No `let` declarations are allowed after a statement or inside `if`, `else`, or `foreach` bodies.

---

## 3. Type System

TabLang is **statically and strictly typed**. There are **no implicit type conversions** (for example, `3 + 1.5` and `let x: float := 3;` are compile-time type errors).

### 3.1 Fundamental Scalar Types

| Type | Description | Default Value | Example Literals |
| --- | --- | --- | --- |
| `bool` | Truth value | `false` | `true`, `false` |
| `int` | Signed integer | `0` | `0`, `42`, `-5` |
| `float` | Floating-point number (requires decimal dot) | `0.0` | `0.0`, `3.14`, `-0.5` |
| `string` | UTF-8 text in double quotes | `""` | `"Ana"`, `"line\n"` |

Supported string escape sequences: `\"`, `\\`, `\n`, `\t`, `\r`.

### 3.2 Record Types (Row Schemas)
A `record` defines a named schema of scalar columns (first-normal-form flat fields of type `bool`, `int`, `float`, or `string`), each with an optional literal default:

```text
record Book {
    title: string;
    year: int := 2000;
    price: float := 0.0;
    inStock: bool := true;
}
```

- Every field name within a `record` must be unique.
- Field defaults must be scalar literals matching the declared field type (optional leading `-` is allowed on `int` and `float` literals).
- If a field omits `:= default`, it uses its scalar type's default value (`false`, `0`, `0.0`, or `""`).
- The default value of a `Record` variable is a record instance populated with each field's schema default in declaration order.

### 3.3 Table Types
A table is an ordered collection of rows conforming to a record schema:

- **Named table type:** `Table<RecordName>` (e.g., `Table<Book>`), where `RecordName` is a previously declared `record`.
- **Projected table type:** Produced by a `from ... select ...` query when deduced via `let`. Its schema consists of the selected column names and their scalar types in selection order.
- **Default value:** An empty table (`0` rows).
- **Value semantics:** Assigning one record or table variable to another copies its value (`s2 := s1;` copies all fields; mutating `s2.age` does not mutate `s1.age`).

---

## 4. Variable Declarations & Initialization (`let`)

Variables are declared with `let` using one of three forms:

| Form | Syntax | Semantics |
| --- | --- | --- |
| **Typed, default-initialized** | `let a: int;` | `a` has type `int` and starts at `int`'s default value (`0`). |
| **Type-deduced** | `let a := 10;` | `a`'s type (`int`) is deduced from the right-hand side expression or `select` query, and `a` is initialized to its result. |
| **Typed and initialized** | `let a: float := 3.0;` | `a` has type `float`; the right-hand side must also have type `float` (no implicit widening) and initializes `a`. |

> **Disallowed:** Bare `let a;` without a type annotation or initializer is a **syntax error**—every variable's static type must be known at declaration time.

### Global vs. Local Initialization
- **Local `let` (in `fn` or `run`):** The right-hand side of `:=` may be any valid expression or `from ... select ...` query, evaluated in declaration order when the block executes.
- **Global `let`:** Registered in the global symbol table before `run`. If initialized with `:=`, the initializer is evaluated before `run` begins (or restricted to constant/default expressions prior to `run`).
- **No redeclaration:** Declaring two variables with the same name in the same scope is a semantic error. Local declarations may shadow global identifiers.

---

## 5. Literals, Constructors & Access

### 5.1 Named Record Literals
Constructs a value of a declared `record` type by naming fields:

```text
let s := Student{name: "Ion", age: 19, grade: 7.0};
let freshman := Student{name: "Mara"};   // age := 18, grade := 5.0 from schema defaults
let blank := Student{};                  // allowed if all fields have defaults (every scalar field has at least its type default)
```

Rules:
- Every specified `field` must exist in `RecordName` and have the exact field type.
- No field may be specified more than once in the same literal.
- Any omitted field is automatically filled with its schema default (or the scalar type default if the `record` field had no explicit `:=` default).

### 5.2 Anonymous Row Literals (in `insert`)
Inside `into <table> insert ...;`, the target table's `RecordName` is already known, so the record type prefix may be omitted:

```text
into students insert {name: "Ana", age: 17, grade: 9.5};
```

The same field validation and schema-default fill-in rules apply.

### 5.3 Empty Table Constructor
Creates an empty table value of type `Table<RecordName>`:

```text
let archive := Table<Student>{};
students := Table<Student>{};   // clears all rows
```

### 5.4 Field Access (`r.field`)
Reads or writes a field on a record variable:

```text
s.age := s.age + 1;
Print(s.name);
```

Field access has the form `ID.ID` (a single AST leaf); `ID` must be a variable of a `record` type and the second `ID` must be a declared field of that record.

---

## 6. Expressions & Operators

### 6.1 Operator Precedence & Associativity
Listed from **highest** precedence (tightest binding) to **lowest**:

| Precedence | Operators | Associativity | Operand Types | Result Type |
| --- | --- | --- | --- | --- |
| 7 (highest) | `-x`, `not x`, `#x` | Prefix unary (right) | `-`: `int` or `float`<br>`not`: `bool`<br>`#`: `Table<R>` | Same numeric type<br>`bool`<br>`int` (row count) |
| 6 | `*`, `/`, `%` | Left | `*`, `/`: `(int, int)` or `(float, float)`<br>`%`: `(int, int)` only | Same numeric type<br>`int` |
| 5 | `+`, `-` | Left | `(int, int)` or `(float, float)` | Same numeric type |
| 4 | `<`, `<=`, `>`, `>=` | **Non-associative** | `(int, int)` or `(float, float)` | `bool` |
| 3 | `==`, `!=` | **Non-associative** | Matching scalar types (`bool`, `int`, `float`, `string`) | `bool` |
| 2 | `and` | Left | `(bool, bool)` | `bool` |
| 1 (lowest) | `or` | Left | `(bool, bool)` | `bool` |

### 6.2 Semantics Notes
- **Non-associative comparisons:** Chained comparisons such as `a < b < c` or `a == b == c` are **syntax errors**; write `a < b and b < c`.
- **Short-circuiting:** `and` and `or` evaluate left-to-right with short-circuit semantics.
- **Division / remainder by zero:** Evaluating `/` or `%` with a zero right-hand operand (`0` or `0.0`) aborts execution with a runtime error (exit code `3`) reporting the source line.
- **Table row count (`#`):** `#students` returns an `int` equal to the current number of rows in `students` (e.g., `if (#students > 0) { ... }`).

---

## 7. Statements, Functions & Built-ins

### 7.1 Assignment (`:=`)
Assigns a new value to a variable (`x`) or record field (`r.field`):

```text
x := x + 1;
s.grade := 10.0;
adults := from students select name, age, grade where age >= 18;
```

The left-hand side and right-hand side must have compatible static types.

### 7.2 Conditional (`if` / `else`)
```text
if (n % 2 == 0) {
    Print("even");
} else {
    Print("odd");
}
```
- The condition inside `(...)` must have type `bool`.
- Braces `{ ... }` are **mandatory** on both `if` and `else` branches (eliminating dangling-`else` ambiguity).
- `else { ... }` is optional.
- Branch bodies hold statements only (no `let` declarations).

### 7.3 Table Iteration (`foreach`)
Iterates over the rows of a table in insertion order:

```text
let b: Book;
foreach (b in books) {
    Print(b.title);
}
```
- The loop variable `b` must be declared in the enclosing block's `let` declarations section.
- `books` must be a table variable of type `Table<R>`, and `b` must have record type `R`.
- Braces `{ ... }` are mandatory and hold statements only.

### 7.4 Functions (`fn`) & `return`
Global functions take zero or more typed parameters and declare an explicit return type after `->`:

```text
fn clampGrade(g: float, low: float, high: float) -> float {
    let res := g;
    if (res < low) {
        res := low;
    }
    if (res > high) {
        res := high;
    }
    return res;
}
```
- Parameters are passed by value.
- Argument count and types at every call site `f(e1, e2, ...)` must match the function's parameter list exactly.
- Every `return expr;` inside `fn` must match the declared return type after `->`.
- Function calls may be used inside expressions or as standalone statements (`inc(3);`).

### 7.5 Built-in Output Statements
- **`Print(expr);`** — Evaluates `expr` (of scalar type `bool`, `int`, `float`, or `string`) and prints its formatted representation to `stdout` followed by a newline (`\n`). (`bool` prints as `true` or `false`).
- **`Show(tableExpr);`** — Evaluates `tableExpr` (any table value) and prints an aligned ASCII table with column headers and row values to `stdout`.

---

## 8. Relational Table Queries

All relational queries use a **table-first** clause structure (`into <table> ...` or `from <table> ...`), placing the target table in scope before any column expressions are parsed and type-checked.

### 8.1 Query Scope Rules
In `select`, `update`, and `delete` queries on a table `t` of `Table<R>`:
1. Opening `from t` creates a **query scope** whose parent is the enclosing block scope (`run` or `fn`).
2. Every field of `R` is bound directly in this query scope as a bare identifier (`age`, `grade`, `name`), **shadowing** any local or global variable with the same name.
3. Non-shadowed variables from enclosing scopes (such as a threshold parameter `minAge`) remain accessible inside `set` and `where` expressions.
4. If present, the `where cond` expression must have type `bool`.

### 8.2 `insert` — Appending Rows
Appends one or more rows to the end of table `t`:

```text
into students insert s;
into students insert Student{name: "Ion", age: 19, grade: 7.0};
into students insert
    {name: "Ana", age: 17, grade: 9.5},
    {name: "Dan", grade: 8.25};
```
- Target `t` must be a variable of type `Table<R>`.
- Each comma-separated item may be:
  - an expression of type `R` (e.g., a record variable `s`, a `Student{...}` literal, or a function call returning `Student`), or
  - an anonymous row literal `{field: expr, ...}` (or `{}`), validated against schema `R` with omitted fields filled from `R`'s defaults.

### 8.3 `update` — Modifying Matching Rows
Updates one or more columns on rows matching an optional `where` filter:

```text
from students update grade = grade + 0.5, age = age + 1 where age >= 18;
from students update grade = 10.0;
```
- Note the single `=` inside column assignments (`col = expr`), distinct from variable assignment `:=`.
- Each left-hand column name must be a field of `t`'s record type `R`, and the right-hand `expr` (evaluated in the query scope for the current row) must match that column's type.
- Without `where`, every row in `t` is updated.

### 8.4 `delete` — Removing Matching Rows
Removes rows from `t` in place:

```text
from students delete where grade < 5.0;
from students delete;
```
- Evaluates the `where` condition per row and removes all rows where it evaluates to `true`.
- Without `where`, removes all rows from `t`.

### 8.5 `select` — Projecting & Filtering Rows
Projects a non-empty list of distinct columns from `t`, optionally filtered by `where`:

```text
// 1. Standalone statement: prints projected result table (same format as Show)
from students select name, age where age >= 18;

// 2. Type-deduced binding: creates a new projected table without boilerplate records
let adults := from students select name, age where age >= 18;

// 3. Assignment / typed binding into a declared Table<TargetRecord>
let names: Table<Name> := from students select name where age >= 18;
names := from students select name;
```

Rules:
- Every selected column must exist in `t`'s record schema `R`, with no duplicate column names in the same `select` list.
- When assigned or bound to an explicit `Table<TargetRecord>`, `TargetRecord` must contain the exact same field names and types as the selected columns (rows are constructed in `TargetRecord`'s field order).
- When bound via type deduction (`let adults := from students select ...;`), `adults` receives a projected table type with the selected columns and types in selection order, usable with `Show(adults)` and `#adults`.

---

## 9. Toolchain, Diagnostics & Exit Codes

### Command-Line Interface
```text
./tablang [--parse-only] [--ast] <file.tl>
```
- `--parse-only`: Runs lexing and parsing only; exits `0` on valid syntax without writing `tables.txt` or evaluating `run`.
- `--ast`: Prints the ASTs of executable statements in `run` prior to evaluating them.
- Default run: Parses, performs semantic analysis, writes all scopes and symbols to `./tables.txt`, and (if error-free) evaluates `run`.

### Exit Codes

| Exit Code | Stage | Format on `stderr` | `tables.txt` Written? |
| --- | --- | --- | --- |
| `0` | Success | *(empty)* | Yes (except `--parse-only`) |
| `1` | Syntax / Lexical Error | `syntax error at line N: ...` | No |
| `2` | Semantic Error(s) | `error at line N: ...` (names identifier/field) | Yes |
| `3` | Runtime Error | `runtime error at line N: ...` (e.g., division by zero) | Yes |

---

## 10. Reference Grammar Summary (LALR(1), Zero Conflicts)

```ebnf
program       ::= globals? run_block
globals       ::= (record_def | var_decl | fn_def)+

prim_type     ::= "bool" | "int" | "float" | "string"
type          ::= prim_type | ID | "Table" "<" ID ">"

record_def    ::= "record" ID "{" field_decl+ "}"
field_decl    ::= ID ":" prim_type (":=" field_default)? ";"
field_default ::= "-"? INT_LIT | "-"? FLOAT_LIT | STR_LIT | "true" | "false"

var_decl      ::= "let" ID ":" type ";"
                | "let" ID ":" type ":=" rvalue ";"
                | "let" ID ":=" rvalue ";"
rvalue        ::= expr | select_query

fn_def        ::= "fn" ID "(" param_list? ")" "->" type block
param_list    ::= param ("," param)*
param         ::= ID ":" type

run_block     ::= "run" block
block         ::= "{" "}"
                | "{" var_decl+ "}"
                | "{" stmt+ "}"
                | "{" var_decl+ stmt+ "}"
stmt_block    ::= "{" stmt* "}"

stmt          ::= assign_stmt | core_stmt | table_stmt
lvalue        ::= ID | ID "." ID
assign_stmt   ::= lvalue ":=" rvalue ";"

core_stmt     ::= "if" "(" expr ")" stmt_block ("else" stmt_block)?
                | "foreach" "(" ID "in" ID ")" stmt_block
                | ID "(" arg_list? ")" ";"
                | "Print" "(" expr ")" ";"
                | "Show" "(" expr ")" ";"
                | "return" expr ";"

from_head     ::= "from" ID
select_query  ::= from_head "select" ID ("," ID)* ("where" expr)?

table_stmt    ::= "into" ID "insert" insert_item ("," insert_item)* ";"
                | from_head "update" set_item ("," set_item)* ("where" expr)? ";"
                | from_head "delete" ("where" expr)? ";"
                | select_query ";"

insert_item   ::= expr | "{" field_inits? "}"
set_item      ::= ID "=" expr
field_inits   ::= ID ":" expr ("," ID ":" expr)*
arg_list      ::= expr ("," expr)*

expr          ::= INT_LIT | FLOAT_LIT | STR_LIT | "true" | "false"
                | lvalue
                | ID "(" arg_list? ")"
                | ID "{" field_inits? "}"
                | "Table" "<" ID ">" "{" "}"
                | "(" expr ")"
                | "-" expr | "not" expr | "#" expr
                | expr ("*" | "/" | "%") expr
                | expr ("+" | "-") expr
                | expr ("<" | "<=" | ">" | ">=") expr
                | expr ("==" | "!=") expr
                | expr "and" expr
                | expr "or" expr
```
