run {
    let u := from t select a;
    let v: Table<Name> := from t select a, b where a >= 18;
    let w: Table<Name> := Table<Name>{};

    into t insert x;
    into t insert x, y, z;
    into t insert Student{name: "A", age: 1}, {name: "B"}, {}, f(1);
    into t insert {};
    into t insert {a: 1 + 2, b: "x"};

    from t update a = 1;
    from t update a = 1, b = a + 2, c = f(a);
    from t update a = 1 where a > 0 and b < 2;

    from t delete;
    from t delete where a == 1 or not b;

    from t select a;
    from t select a, b, c;
    from t select a where a != 0;

    x := from t select a;
    s.f := from t select a;
}
