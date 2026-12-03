const std = @import("std");

const input = @embedFile("input.txt"); // path is relative to this .zig file

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit(); // frees everything at once
    const alloc = arena.allocator();
    var counts = std.AutoHashMap(i64, usize).init(alloc);
    defer counts.deinit();

    var lines = std.mem.tokenizeScalar(u8, input, '\n');
    while (lines.next()) |line| {
        const n = try std.fmt.parseInt(i64, std.mem.trimEnd(u8, line, "\r"), 10);
        const entry = try counts.getOrPut(n);
        if (!entry.found_existing) entry.value_ptr.* = 0;
        entry.value_ptr.* += 1;
    }

    const Pair = struct { num: i64, count: usize };

    const pairs = try alloc.alloc(Pair, counts.count());
    defer alloc.free(pairs);

    var it = counts.iterator();
    var i: usize = 0;
    while (it.next()) |e| : (i += 1) {
        pairs[i] = .{ .num = e.key_ptr.*, .count = e.value_ptr.* };
    }

    std.mem.sort(Pair, pairs, {}, struct {
        fn desc(_: void, a: Pair, b: Pair) bool {
            return a.count > b.count;
        }
    }.desc);

    var answer: i64 = 1;
    for (pairs[0..@min(3, pairs.len)]) |p| {
        answer *= p.num;
    }
    std.debug.print("The answer is: {d}\n", .{answer});
}
