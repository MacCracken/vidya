const std = @import("std");

pub fn main() !void {
    const n: usize = 20_000_000;
    const s = try std.heap.page_allocator.alloc(u8, n + 1);
    @memset(s, 1);
    var i: usize = 2;
    while (i * i <= n) : (i += 1) {
        if (s[i] != 0) {
            var j = i * i;
            while (j <= n) : (j += i) s[j] = 0;
        }
    }
    var count: u64 = 0;
    i = 2;
    while (i <= n) : (i += 1) {
        if (s[i] != 0) count += 1;
    }
    std.debug.print("{d}\n", .{count});
}
