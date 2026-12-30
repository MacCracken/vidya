fn main() {
    let n: usize = 400;
    let mut a = vec![0f64; n * n];
    let mut b = vec![0f64; n * n];
    let mut c = vec![0f64; n * n];
    for i in 0..n * n { a[i] = (i % 7) as f64; b[i] = (i % 5) as f64; }
    for i in 0..n {
        for k in 0..n {
            let x = a[i * n + k];
            for j in 0..n { c[i * n + j] += x * b[k * n + j]; }
        }
    }
    let mut sum = 0f64;
    for i in 0..n * n { sum += c[i]; }
    println!("{}", sum as i64);
}
