const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;
const cos = std.math.cos;
const sin = std.math.sin;
const PI = std.math.pi;

const MapInfo = struct {
    positions: []Vec2,
    dimens: Vec2,

    fn checkOob(self: *const MapInfo, coords: Vec2) bool {
        return coords[0] > self.dimens[0] - 1 or coords[0] < 0 or coords[1] > self.dimens[1] - 1 or coords[1] < 0;
    }
};

const Vec2 = [2]isize;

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

    const map = try parseInput(gpa, &reader.interface);
    defer gpa.free(map.positions);

    std.mem.sort(Vec2, map.positions, {}, byLocation);

    var count: u32 = 0;

    for (map.positions, 0..) |pos, idx| {
        for (idx..map.positions.len - 1) |i| {
            const diff: Vec2 = .{ map.positions[i][0] - pos[0], map.positions[i][1] - pos[1] };
            const rotated: Vec2 = .{ diff[1], -diff[0] };

            const upper_left = pos;
            const upper_right = add(upper_left, diff);
            const lower_right = add(upper_right, rotated);
            const lower_left = add(lower_right, .{ -diff[0], -diff[1] });

            // Check bounds of each one
            if (map.checkOob(upper_left) or map.checkOob(upper_right) or map.checkOob(lower_right) or map.checkOob(lower_left)) {
                continue;
            }
            // Check lower_right now behind y plane of upper_left OR upper_right same y plane
            if (upper_right[0] == pos[0]) continue;
            if (lower_right[0] <= pos[0]) continue;

            // Check fullfilled
            count += @intFromBool(contains(map.positions, upper_right) and contains(map.positions, lower_right) and contains(map.positions, lower_left));
            std.debug.print("Found square {any}\n", .{.{ upper_left, upper_right, lower_right, lower_left }});
        }
    }

    std.debug.print("{d}\n", .{count});
}

fn contains(positions: []const Vec2, coords: Vec2) bool {
    for (positions) |pos| {
        if (pos[0] == coords[0] and pos[1] == coords[1]) return true;
    }
    return false;
}

fn byLocation(_: void, lhs: Vec2, rhs: Vec2) bool {
    if (lhs[0] != rhs[0]) return lhs[0] < rhs[0];
    return lhs[1] > rhs[1];
}

fn parseInput(allocator: Allocator, reader: *std.Io.Reader) !MapInfo {
    var list: ArrayList(Vec2) = .empty;
    errdefer list.deinit(allocator);

    var y: isize = 0;
    var width: isize = 0;
    while (try reader.takeDelimiter('\n')) |line| : (y += 1) {
        for (line, 0..) |char, x| {
            if (char == '#') {
                try list.append(allocator, .{ @intCast(x), y });
            }
            width = @intCast(x);
        }
    }

    return MapInfo{ .positions = try list.toOwnedSlice(allocator), .dimens = .{ width + 1, y } };
}
