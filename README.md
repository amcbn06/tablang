# TabLang

TabLang is a small statically typed language for working with tables of records. Tables are a built-in type, and a SQL-like query syntax is part of the language itself. The compiler is written in C++ with Flex and Bison.

It is a university project for the course Formal Languages, Automata and Compilers (UAIC).

**[Language reference](REFERENCE.md)**: the full specification (lexical rules, types, expressions, statements, table queries, exit codes and the grammar). It describes the complete language, including parts the compiler does not implement yet.

```
record Student {
    name: string;
    age: int := 18;
    grade: float := 5.0;
}

let students := Table<Student>{};

run {
    into students insert
        Student{name: "Ana", age: 17, grade: 9.5},
        {name: "Ion", age: 19, grade: 7.0};

    from students update grade = grade + 0.5 where age >= 18;
    from students delete where grade < 5.0;

    Print(#students);
    Show(students);
}
```

## Status

Right now `tablang` is a parser. It reads a `.tl` file, checks that it is syntactically valid, and reports the first syntax error. The grammar has no Bison conflicts. Semantic checks (types, scopes) and evaluation are not implemented yet.

## Building

You need `g++` with C++17, `bison` 3.8 and `flex` 2.6.

```bash
make
```

This produces the `tablang` binary in the repository root.

## Usage

```bash
./tablang examples/06-queries.tl
```

A valid program prints nothing and exits with 0. A syntax error is reported on stderr and the exit code is 1:

```
$ ./tablang examples/reject/chained-comparison.tl
syntax error at line 9, unexpected '<'
```

## The language

- **Program shape.** Global declarations (records, variables, functions) come first, then a single `run { ... }` block that is the entry point. Inside any block, all `let` declarations come before the statements.
- **Types.** `bool`, `int`, `float`, `string`, user-defined records, and `Table<Record>`.
- **Records.** Fields have a primitive type and an optional default: `record Book { title: string; year: int; price: float := 0.0; }`. Values are built with `Book{title: "Dune", year: 1965}`, and fields are read and written with `b.year`.
- **Variables.** `let x: int;` (default value), `let x := 5;` (type deduced), `let x: int := 5;`. Assignment uses `:=`.
- **Expressions.** `+ - * / %`, comparisons (`< <= > >= == !=`, non-associative, so `a < b < c` is rejected), the word operators `and`, `or`, `not`, and `#t` for the number of rows in a table.
- **Control flow.** `if (...) { ... } else { ... }` and `foreach (r in table) { ... }`. Braces are mandatory.
- **Functions.** `fn name(a: int, b: float) -> float { ... return ...; }`. Functions are global and cannot be nested.
- **Tables.**
  - `into t insert row, {field: value}, ...;`
  - `from t select a, b where cond` produces a table, so assign it to a table variable (`names := from t select name;`) or use it on its own as a statement.
  - `from t update a = a + 1, b = 0 where cond;`
  - `from t delete where cond;`
- **Output.** `Print(expr);` for values and `Show(table);` for a whole table.
- **Comments.** `// line` and `/* block */`.

More programs are in [`examples/`](examples). The ones in `examples/reject/` are deliberately invalid.

## Tests

```bash
make check
```

This runs the test suite and verifies that the source files contain no comments. Test programs live in `tests/syntax/ok` (must parse) and `tests/syntax/err` (must fail with a specific message, listed in the matching `.expect` file). To install a pre-push hook that runs the checks, use `make hooks`.

## Layout

| Path | Contents |
| --- | --- |
| `src/tablang.l` | Flex lexer |
| `src/tablang.y` | Bison grammar |
| `REFERENCE.md` | Language reference |
| `examples/` | Example programs |
| `tests/` | Test programs and expected results |
| `tools/` | Test runner and check scripts |

## License

MIT, see [LICENSE](LICENSE).
