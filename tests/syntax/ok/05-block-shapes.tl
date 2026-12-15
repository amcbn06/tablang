fn empty() -> int {
}

fn only_decls() -> int {
    let x: int;
    let y := 2;
}

fn only_statements() -> int {
    Print(1);
    Print(2);
}

fn both() -> int {
    let x := 1;
    let y: int;
    Print(x);
    Print(y);
}

run {
    let a := 1;
    Print(a);
}
