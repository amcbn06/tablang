// Rejected: comparisons are non-associative, so a < b < c is a syntax error.
// Write a < b and b < c instead.

run {
    let a := 1;
    let b := 2;
    let c := 3;
    let ok: bool;
    ok := a < b < c;
}
