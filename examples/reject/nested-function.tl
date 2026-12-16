// Rejected: functions are defined at the top level only, never inside another function.

fn outer(x: int) -> int {
    fn inner(y: int) -> int {
        return y;
    }
    return x;
}

run {
}
