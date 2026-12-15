run {
    let s := Student{name: "Ion", age: 19, grade: 7.0};
    let blank := Student{};
    let freshman := Student{name: "Mara"};
    let t := Table<Student>{};
    let u: Table<Student> := Table<Student>{};

    s.age := s.age + 1;
    Print(s.name);
    t := Table<Student>{};
    Print(f(Student{name: "A"}, s.age));
    Print(#t);
    Print(s.age * 2 + blank.age);
    blank := Student{name: "B", age: s.age - 1};
}
