record Book {
    title: string;
    year: int;
    price: float := 0.0;
}

let books: Table<Book>;

fn total(t: Table<Book>, minYear: int) -> float {
    let sum := 0.0;
    let r: Book;
    foreach (r in t) {
        if (r.year >= minYear) {
            sum := sum + r.price;
        }
    }
    return sum;
}

run {
    let b := Book{title: "Dune", year: 1965, price: 9.5};
    into books insert b, {title: "Foundation", year: 1951, price: 8.0};

    Print(#books);
    foreach (b in books) {
        Print(b.title);
    }
    Print(total(books, 1950));
    Show(books);
}
