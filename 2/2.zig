const std: type = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    // const waypoints = [_]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };

    var input = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
    defer input.close(io);

    var buff: [4096]u8 = undefined;
    const bytes_read = try input.readPositional(io, &.{&buff}, 0);
    const raw = buff[0..bytes_read];
    const instructions = std.mem.trimEnd(u8, raw, "\r\n");

    var color_counts = std.AutoHashMap(u8, usize).init(alloc);
    for (instructions) |i| {
        const entry = try color_counts.getOrPut(i);
        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }
        entry.value_ptr.* += 1;
    }

    var it = color_counts.iterator();
    var distance: usize = 0;
    while (it.next()) |entry| {
        distance += (entry.value_ptr.* - 1) * 6;
        distance += 5;
    }
    std.debug.print("The answer is {d}\n", .{distance});
}
