record Student {
    name: string;
    age: int := 18;
    grade: float := 5.0;
    passed: bool := true;
    delta: int := -5;
    ratio: float := -0.5;
    tag: string := "x";
    off: bool := false;
}

record Name {
    name: string;
}

let students: Table<Student>;
let first := Student{name: "Ion", age: 19};

run {
}
