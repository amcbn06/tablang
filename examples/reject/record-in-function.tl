// Rejected: records are defined at the top level only, never inside a function or run.

fn f(x: int) -> int {
    record P { a: int; }
    return x;
}

run {
}
