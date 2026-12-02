const std = @import("std");
const parseInt = std.fmt.parseInt;

const repeatSize = 6;

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var it = init.minimal.args.iterate();
    _ = it.next();

    const path = it.next() orelse {
        return error.MissingArgument;
    };

    const solution = try std.fmt.parseInt(u32, it.next() orelse return error.MissingArgument, 10);

    var offsets: std.ArrayList(u8) = .empty;
    defer offsets.deinit(gpa);

    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var c: [1]u8 = undefined;

    var reader = file.reader(io, &c);
    while (reader.interface.takeByte()) |char| {
        const nextOffset: u8 = switch (char) {
            'r' => 0,
            'o' => 1,
            'y' => 2,
            'g' => 3,
            'b' => 4,
            'v' => 5,
            '\n' => continue,
            else => {
                std.debug.print("unknown byte: {d}\n", .{char});
                return error.UnknownInput;
            },
        };

        try offsets.append(gpa, nextOffset);
    } else |err| switch (err) {
        error.EndOfStream => {},
        else => return err,
    }

    switch (solution) {
        1 => try solve_part_1(offsets),
        2 => try solve_part_2(offsets),
        else => unreachable,
    }
}

fn byDistance(_: void, lhs: u8, rhs: u8) bool {
    if (lhs == 0) return rhs != 0;
    if (rhs == 0) return false;
    return lhs > rhs;
}

pub fn solve_part_2(offsets: std.ArrayList(u8)) !void {
    std.mem.sort(u8, offsets.items, {}, byDistance);
    try solve_part_1(offsets);
}

pub fn solve_part_1(offsets: std.ArrayList(u8)) !void {
    var currentOffset: u8 = 0;
    var count: u32 = 0;

    for (offsets.items) |nextOffset| {
        if (nextOffset > currentOffset) {
            count += nextOffset - currentOffset;
        } else if (nextOffset < currentOffset) {
            count += repeatSize - (currentOffset - nextOffset);
        } else {
            count += 6;
        }
        currentOffset = nextOffset;
    }

    std.debug.print("{d}\n", .{count});
}
