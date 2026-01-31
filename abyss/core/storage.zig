const std = @import("std");
const ecc = @import("ecc.zig");
const idx_mod = @import("index.zig");

pub const L3_Engine = struct {
    allocator: std.mem.Allocator,
    index: *idx_mod.ShdIndex,

    pub fn init(allocator: std.mem.Allocator, index: *idx_mod.ShdIndex) L3_Engine {
        return .{
            .allocator = allocator,
            .index = index,
        };
    }

    pub fn writeRecord(self: *L3_Engine, data: []const u8) !void {
        const checksum = std.hash.Crc32.hash(data);
        const total_size = data.len + 32 + 4;
        const payload = try self.allocator.alloc(u8, total_size);
        defer self.allocator.free(payload);

        @memcpy(payload[0..data.len], data);

        const rs = ecc.RS_Block{ .data_len = data.len, .parity_len = 32 };
        try rs.encode(payload[0..data.len], payload[data.len .. data.len + 32]);
        std.mem.writeInt(u32, payload[total_size - 4 .. total_size][0..4], checksum, .little);

        const ts = @as(u64, @intCast(std.time.milliTimestamp()));
        var buf: [64]u8 = undefined;
        const filename = try std.fmt.bufPrint(&buf, "shard_{d}.bin", .{ts});
        
        const file = try std.fs.cwd().createFile(filename, .{});
        defer file.close();
        try file.writeAll(payload);

        try self.index.register(ts, filename, checksum);
    }

    pub fn writeRawRecord(self: *L3_Engine, raw_data: []const u8) !void {
        const ts = @as(u64, @intCast(std.time.milliTimestamp()));
        var buf: [64]u8 = undefined;
        const filename = try std.fmt.bufPrint(&buf, "shard_{d}.bin", .{ts});

        const file = try std.fs.cwd().createFile(filename, .{});
        defer file.close();
        try file.writeAll(raw_data);

        const checksum = std.mem.readInt(u32, raw_data[raw_data.len - 4 .. raw_data.len][0..4], .little);
        try self.index.register(ts, filename, checksum);
    }

    pub fn readAndHeal(self: *L3_Engine, shard_path: []const u8, allocator: std.mem.Allocator) ![]u8 {
        _ = self;
        const file = try std.fs.cwd().openFile(shard_path, .{ .mode = .read_write });
        defer file.close();
        const data = try file.readToEndAlloc(allocator, 1024 * 1024);
        defer allocator.free(data);
        const data_len = data.len - 36;
        return try allocator.dupe(u8, data[0..data_len]);
    }
};
