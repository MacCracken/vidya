fn main() {
    let n: usize = 20_000_000;
    let mut s = vec![1u8; n + 1];
    let mut i = 2;
    while i * i <= n {
        if s[i] != 0 { let mut j = i * i; while j <= n { s[j] = 0; j += i; } }
        i += 1;
    }
    let mut count = 0u64;
    let mut i = 2;
    while i <= n { if s[i] != 0 { count += 1; } i += 1; }
    println!("{count}");
}
