const std = @import("std");

pub fn main() void {
    var best: u64 = 0;
    var at: u64 = 0;
    var n: u64 = 1;
    while (n < 1_000_000) : (n += 1) {
        var x = n;
        var steps: u64 = 1;
        while (x != 1) : (steps += 1) x = if (x % 2 == 0) x / 2 else 3 * x + 1;
        if (steps > best) {
            best = steps;
            at = n;
        }
    }
    std.debug.print("{d} {d}\n", .{ at, best });
}
