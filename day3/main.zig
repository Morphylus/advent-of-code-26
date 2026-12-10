const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;
const cos = std.math.cos;
const sin = std.math.sin;
const PI = std.math.pi;

const Vec2 = [2]usize;

pub fn add(lhs: Vec2, rhs: Vec2) Vec2 {
    return .{ lhs[0] + rhs[0], lhs[1] + rhs[1] };
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var arg_iterator = init.minimal.args.iterate();
    _ = arg_iterator.next();

    const path = arg_iterator.next() orelse {
        return error.MissingArgument;
    };

    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var buf: [4096]u8 = undefined;
    var reader = file.reader(io, &buf);

    const positions = try parseInput(gpa, &reader.interface);
    defer gpa.free(positions);

    std.mem.sort([2]usize, positions, {}, byLocation);

    std.debug.print("{any}", .{positions});

    for (positions, 0..) |pos, idx| {
        for (idx..positions.len - 1) |i| {
            const upper_left = pos;
            const diff: Vec2 = .{ positions[i][0] - pos[0], positions[i][1] - pos[1] };
            const rotated: Vec2 = .{ diff[1], -diff[0] };
            const upper_right = add(upper_left, diff);
            const lower_right = add(upper_right, rotated);
            const lower_left = add(lower_right, .{ -diff[0], -diff[1] });
        }
    }
}

fn byLocation(_: void, lhs: [2]usize, rhs: [2]usize) bool {
    if (lhs[0] != rhs[0]) return lhs[0] < rhs[0];
    return lhs[1] > rhs[1];
}

fn parseInput(allocator: Allocator, reader: *std.Io.Reader) ![]Vec2 {
    var list: ArrayList(Vec2) = .empty;
    errdefer list.deinit(allocator);

    var y: usize = 0;
    while (try reader.takeDelimiter('\n')) |line| : (y += 1) {
        for (line, 0..) |char, x| {
            if (char == '#') {
                try list.append(allocator, .{ x, y });
            }
        }
    }

    return list.toOwnedSlice(allocator);
}
