<p align="center">
  <img alt="TabLang" src="assets/logo.png" width="300">
</p>

<p align="center">
  <a href="https://github.com/amcbn06/tablang/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/amcbn06/tablang/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue.svg"></a>
</p>

<p align="center"><b>A small statically typed language where tables are a built-in type and SQL-like queries are part of the syntax.</b></p>

The compiler is written in C++ with Flex and Bison. The grammar is LALR(1) with zero conflicts, and the whole project builds with a single `make`.

```rust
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

## Highlights

- **Tables as values.** `Table<Record>` is a type like `int` or `string`. You can store it in a variable, loop over it with `foreach` and print it with `Show`.
- **Queries in the syntax.** `insert`, `select`, `update` and `delete` are statements of the language, not strings passed to a library.
- **Static typing.** `bool`, `int`, `float`, `string`, user-defined records and tables. Types are deduced for `let x := 5;`.
- **Small and strict.** Mandatory braces, declarations before statements, one `run { ... }` entry point and non-associative comparisons, so `a < b < c` is rejected.

## Status

| Stage | State |
| --- | --- |
| Lexer and parser | Done |
| Semantic checks (types, scopes) | Planned |
| Evaluation of programs | Planned |
| Table dump to `tables.txt` | Planned |

Right now `tablang` reads a `.tl` file, checks that it is syntactically valid and reports the first syntax error.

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

## Documentation

- **[Language reference](REFERENCE.md)**: lexical rules, types, expressions, statements, table queries, exit codes and the full grammar. It describes the complete language, including parts the compiler does not implement yet.
- **[`examples/`](examples)**: six programs that walk through the language, from declarations to queries. The ones in `examples/reject/` are deliberately invalid.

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
