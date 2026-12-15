// Global declarations: typed default-init, deduced, and typed + initialized
let gb: bool;
let gi := 10;
let gf: float := 2.5;
let gs: string;

/* Entry block: all local let declarations
   appear at the top of the block before statements. */
run {
    let b := true;
    let i: int := -5;
    let f := 3.14;
    let s: string;

    s := "hello";
    gi := 67;

    Print(gb);
    Print(b);
    Print(i);
    Print(f);
    Print(s);
    Print(gi);
    Print(gf);
    Print(gs);
}
