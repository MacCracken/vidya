fn main() {
    let (mut best, mut at) = (0u64, 0u64);
    let mut n = 1u64;
    while n < 1_000_000 {
        let (mut x, mut steps) = (n, 1u64);
        while x != 1 { x = if x % 2 == 0 { x / 2 } else { 3 * x + 1 }; steps += 1; }
        if steps > best { best = steps; at = n; }
        n += 1;
    }
    println!("{at} {best}");
}
