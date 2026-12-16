record Student {
    name: string;
    age: int := 18;
    grade: float := 5.0;
}

record Name {
    name: string;
}

let students := Table<Student>{};

run {
    let names: Table<Name>;
    let s := Student{name: "Ion", age: 19, grade: 7.0};
    let adults := from students select name, age where age >= 18;

    s.age := s.age + 1;
    into students insert s;
    into students insert
        Student{name: "Ana", age: 17, grade: 9.5},
        {name: "Mara"};

    Print(#students);

    from students update grade = grade + 0.5, age = age + 1 where age >= 18;
    from students update grade = 10.0 where not (grade >= 5.0);
    from students delete where grade < 5.0;

    names := from students select name where age >= 18;
    adults := from students select name, age where age >= 18;
    from students select name, age;

    Show(students);
    Show(adults);
    Show(names);

    from students delete;
}
