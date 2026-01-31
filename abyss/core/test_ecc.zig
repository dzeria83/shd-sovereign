const std = @import("std");
const storage = @import("storage.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    const test_file = "shard_999.bin";
    std.debug.print("[L0 TEST] Attempting to heal {s}...\n", .{test_file});

    const result = storage.L3_Engine.readAndHeal(test_file, allocator) catch |err| {
        std.debug.print("[L0 ERROR] Recovery failed: {any}\n", .{err});
        return;
    };
    defer allocator.free(result);

    std.debug.print("[L0 SUCCESS] Recovered: {s}\n", .{result});
}
