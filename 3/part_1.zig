const std: type = @import("std");

const input = @embedFile("input.txt"); // path is relative to this .zig file

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const Position = struct { x: usize, y: usize };
    var trees = std.AutoHashMap(Position, void).init(alloc);

    var lines = std.mem.tokenizeScalar(u8, input, '\n');
    var y: usize = 0;
    while (lines.next()) |line| {
        var x: usize = 0;
        for (line) |l| {
            if (l == '#') {
                const pos: Position = .{ .x = x, .y = y };
                try trees.put(pos, undefined);
            }
            x += 1;
        }
        y += 1;
    }

    var tree_iterator = trees.iterator();
    var box_count: i32 = 0;
    while (tree_iterator.next()) |it| {
        const max_s: usize = y - it.key_ptr.*.y;
        for (1..max_s) |s| {
            std.debug.print("{d}, {d}\n", .{ it.key_ptr.*.x, it.key_ptr.*.y });
            if (trees.contains(.{ .x = it.key_ptr.*.x + s, .y = it.key_ptr.*.y }) and
                trees.contains(.{ .x = it.key_ptr.*.x, .y = it.key_ptr.*.y + s }) and
                trees.contains(.{ .x = it.key_ptr.*.x + s, .y = it.key_ptr.*.y + s }))
            {
                box_count += 1;
            }
        }
    }

    std.debug.print("There are {d} boxes\n", .{box_count});
}
