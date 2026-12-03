const std: type = @import("std");

pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const io = init.io;

    const waypoints = [_]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };
    var input = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
    defer input.close(io);

    var buff: [4096]u8 = undefined;
    const bytes_read = try input.readPositional(io, &.{&buff}, 0);

    std.debug.print("{s}\n", .{buff[0..bytes_read]});

    var distance: usize = 0;
    var curr_pos: usize = 0;
    for (0..bytes_read - 1) |i| {
        const next_char = buff[i];
        var traveled: usize = 0;
        while (next_char != waypoints[curr_pos]) {
            if (curr_pos >= 5) {
                curr_pos = 0;
            } else {
                curr_pos += 1;
            }
            traveled += 1;
        }
        if (traveled == 0) {
            traveled = 6;
        }
        std.debug.print("Traveled: {d}\n", .{traveled});
        distance += traveled;
    }
    std.debug.print("The answer is: {d}\n", .{distance});
}
