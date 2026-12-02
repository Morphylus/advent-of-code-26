const std = @import("std");
const print = std.debug.print;
const parseInt = std.fmt.parseInt;

const OccurencePair = struct { count: u32 = 0, value: u32 = 0 };

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    var it = init.minimal.args.iterate();
    _ = it.next();

    const path = it.next() orelse {
        return error.MissingArgument;
    };

    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var occurences = std.AutoHashMap(u32, u32).init(gpa);
    defer occurences.deinit();

    var file_buffer: [10]u8 = undefined;
    var reader = file.reader(io, &file_buffer);

    while (try reader.interface.takeDelimiter('\n')) |line| {
        const num: u32 = try parseInt(u32, line, 10);

        const gop = try occurences.getOrPut(num);
        if (!gop.found_existing) {
            gop.value_ptr.* = 0;
        }
        gop.value_ptr.* += 1;
    }

    var iterator = occurences.iterator();

    var occPairs: std.ArrayList(OccurencePair) = .empty;
    defer occPairs.deinit(gpa);

    while (iterator.next()) |entry| {
        try occPairs.append(gpa, OccurencePair{ .count = entry.value_ptr.*, .value = entry.key_ptr.* });
    }

    std.mem.sort(OccurencePair, occPairs.items, {}, byCountMin);

    print("{d}\n", .{occPairs.items[0].value * occPairs.items[1].value * occPairs.items[2].value});
}

fn byCountMax(_: void, lhs: OccurencePair, rhs: OccurencePair) bool {
    return lhs.count > rhs.count;
}

fn byCountMin(_: void, lhs: OccurencePair, rhs: OccurencePair) bool {
    return lhs.count < rhs.count;
}
