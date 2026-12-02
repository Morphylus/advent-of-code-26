const std = @import("std");
const parseInt = std.fmt.parseInt;

const repeatSize = 6;

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var arg_iterator = init.minimal.args.iterate();
    _ = arg_iterator.next();

    const path = arg_iterator.next() orelse {
        return error.MissingArgument;
    };

    const solution = try std.fmt.parseInt(u32, arg_iterator.next() orelse return error.MissingArgument, 10);

    var offsets: std.ArrayList(u8) = .empty;
    defer offsets.deinit(gpa);

    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var c: [1]u8 = undefined;

    var reader = file.reader(io, &c);
    while (reader.interface.takeByte()) |char| {
        const nextOffset: u8 = try determineOffset(char) orelse continue;

        try offsets.append(gpa, nextOffset);
    } else |err| switch (err) {
        error.EndOfStream => {},
        else => return err,
    }

    const res = try switch (solution) {
        1 => solve_part_1(offsets.items),
        2 => solve_part_2(offsets.items),
        else => error.InvalidPuzzleNumber,
    };

    std.debug.print("{d}\n", .{res});
}

fn determineOffset(char: u8) !?u8 {
    return switch (char) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        '\n' => null,
        else => error.UnknownInput,
    };
}

fn byDistance(_: void, lhs: u8, rhs: u8) bool {
    if (lhs == 0) return rhs != 0;
    if (rhs == 0) return false;
    return lhs > rhs;
}

pub fn solve_part_1(offsets: []const u8) u32 {
    var currentOffset: u8 = 0;
    var count: u32 = 0;

    for (offsets) |nextOffset| {
        if (nextOffset > currentOffset) {
            count += nextOffset - currentOffset;
        } else if (nextOffset < currentOffset) {
            count += repeatSize - (currentOffset - nextOffset);
        } else {
            count += repeatSize;
        }
        currentOffset = nextOffset;
    }
    return count;
}

pub fn solve_part_2(offsets: []u8) u32 {
    std.mem.sort(u8, offsets, {}, byDistance);
    return solve_part_1(offsets);
}

fn parseOffsets(gpa: std.mem.Allocator, input: []const u8) !std.ArrayList(u8) {
    var offsets: std.ArrayList(u8) = .empty;
    errdefer offsets.deinit(gpa);

    for (input) |char| {
        const offset = (try determineOffset(char)) orelse continue;
        try offsets.append(gpa, offset);
    }
    return offsets;
}

test "part 1: example 1" {
    const gpa = std.testing.allocator;

    var offsets = try parseOffsets(gpa, "roygbv");
    defer offsets.deinit(gpa);

    try std.testing.expectEqual(@as(u32, 11), solve_part_1(offsets.items));
}

test "part 1: example 2" {
    const gpa = std.testing.allocator;

    var offsets = try parseOffsets(gpa, "vbgyor");
    defer offsets.deinit(gpa);

    try std.testing.expectEqual(@as(u32, 30), solve_part_1(offsets.items));
}

test "part 1: example 3" {
    const gpa = std.testing.allocator;

    var offsets = try parseOffsets(gpa, "vvvvvv");
    defer offsets.deinit(gpa);

    try std.testing.expectEqual(@as(u32, 35), solve_part_1(offsets.items));
}
