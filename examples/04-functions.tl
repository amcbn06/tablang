let counter := 0;

fn doubleIt(x: int) -> int {
    return x * 2;
}

fn zero() -> int {
    return 0;
}

fn shift(a: int, b: float, up: bool) -> float {
    let r := b;
    if (up and a > 0) {
        r := r + 1.0;
    } else {
        r := r - 1.0;
    }
    return r;
}

fn inc(by: int) -> int {
    counter := counter + by;
    return counter;
}

run {
    let a := doubleIt(4) + zero();
    inc(3);
    Print(a);
    Print(shift(1, 2.5, true));
    Print(doubleIt(inc(1)));
}
