// Rejected: all let declarations of a block come first, before its first statement.

run {
    let x: int;
    x := 1;
    let y: int;
    Print(x);
}
