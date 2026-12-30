const std = @import("std");

pub fn main() !void {
    const n: usize = 400;
    const gpa = std.heap.page_allocator;
    const a = try gpa.alloc(f64, n * n);
    const b = try gpa.alloc(f64, n * n);
    const c = try gpa.alloc(f64, n * n);
    @memset(c, 0);
    for (0..n * n) |i| {
        a[i] = @floatFromInt(i % 7);
        b[i] = @floatFromInt(i % 5);
    }
    for (0..n) |i| {
        for (0..n) |k| {
            const x = a[i * n + k];
            for (0..n) |j| c[i * n + j] += x * b[k * n + j];
        }
    }
    var sum: f64 = 0;
    for (c) |v| sum += v;
    std.debug.print("{d}\n", .{@as(i64, @intFromFloat(sum))});
}
