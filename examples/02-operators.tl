run {
    let a := 7;
    let b: int := 2;
    let f := 1.5;
    let p := true;
    let q: bool := false;

    // Arithmetic operators
    Print(a + b);
    Print(a - b);
    Print(a * b);
    Print(a / b);
    Print(a % b);
    Print(-a);
    Print(f * 2.0 - 0.5);

    // Relational and equality operators (non-associative)
    Print(a < b);
    Print(a <= b);
    Print(a > b);
    Print(a >= b);
    Print(a == b);
    Print(a != b);
    Print("x" == "y");

    // Word-based logical operators
    Print(p and q);
    Print(p or q);
    Print(not p);
    Print(p or q and not p);

    // Mixed precedence
    Print(1 + 2 * 3 < 4 and not q);
    Print((a + b) * (a - b) / 2);
}
