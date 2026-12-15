fn f(a: int, b: int) -> int {
    return a + b;
}

fn g() -> int {
    return 1;
}

run {
    if (a) { if (b) { if (c) { Print(1); } else { Print(2); } } }
    foreach (r in t) { if (r) { foreach (q in u) { Print(q); } } }
    f(1, 2);
    f(1, 2 + 3, g());
    x := f(1, 2) + g();
    x := (f(1, 2));
    Show(t);
    Show(f(1, 2));
    if (x) { } else { }
    foreach (r in t) { }
}
