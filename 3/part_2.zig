const std: type = @import("std");

const input = @embedFile("input.txt"); // path is relative to this .zig file

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const Position = struct { x: i32, y: i32 };
    var trees = std.AutoHashMap(Position, void).init(alloc);

    var lines = std.mem.tokenizeScalar(u8, input, '\n');
    var y: i32 = 0;
    while (lines.next()) |line| {
        var x: i32 = 0;
        for (line) |l| {
            if (l == '#') {
                const pos: Position = .{ .x = x, .y = y };
                try trees.put(pos, undefined);
            }
            x += 1;
        }
        y += 1;
    }

    var tree_interator = trees.iterator();
    var box_count: i32 = 0;
    while (tree_interator.next()) |it| {
        var inner_iterator = trees.iterator();
        while (inner_iterator.next()) |in_it| {
            if (it.key_ptr.*.x == in_it.key_ptr.*.x and it.key_ptr.*.y == in_it.key_ptr.*.y) {
                continue;
            }
            const delta_x = in_it.key_ptr.*.x - it.key_ptr.*.x;
            const delta_y = in_it.key_ptr.*.y - it.key_ptr.*.y;

            if (trees.contains(.{ .x = it.key_ptr.*.x - delta_y, .y = it.key_ptr.*.y + delta_x }) and
                trees.contains(.{ .x = in_it.key_ptr.*.x - delta_y, .y = in_it.key_ptr.*.y + delta_x }))
            {
                box_count += 1;
            }
        }
    }
    std.debug.print("There are {d} boxes\n", .{@divExact(box_count, 4)});
}
