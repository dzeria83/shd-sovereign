const std = @import("std");

pub fn secureBinary(allocator: std.mem.Allocator, bin_path: []const u8) !void {
    const file = try std.fs.cwd().openFile(bin_path, .{ .mode = .read_write });
    defer file.close();

    const data = try file.readToEndAlloc(allocator, 10 * 1024 * 1024);
    defer allocator.free(data);

    // ვაგენერირებთ უნიკალურ ბეჭედს (Anatomy Seal)
    var hash: u32 = 0x5444; // SHD signature base
    for (data) |byte| {
        hash = hash ^ byte;
    }

    try file.seekFromEnd(0);
    try file.writer().print("\n[VAULT_SEAL:{X}]", .{hash});
}
