const std = @import("std");
const storage = @import("storage.zig");

// ლაბორატორიული მარილი - ცვლის ჰეშის საბოლოო სახეს
const SALT = "ABYSS_LAB_2026_SALT_SECURE";

pub const NetConfig = struct {
    key_hash: [64]u8,

    pub fn load() NetConfig {
        var hashed: [64]u8 = undefined;
        const file = std.fs.cwd().openFile("shd.conf", .{}) catch {
            return .{ .key_hash = [_]u8{0} ** 64 };
        };
        defer file.close();

        var buf: [128]u8 = undefined;
        const len = file.readAll(&buf) catch 0;
        
        var hasher = std.crypto.hash.sha2.Sha512.init(.{});
        hasher.update(buf[0..len]);
        hasher.update(SALT);
        hasher.final(&hashed);
        
        return .{ .key_hash = hashed };
    }
};

pub const NetNode = struct {
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) NetNode {
        return NetNode{ .allocator = allocator };
    }

    pub fn startServer(self: *NetNode, engine: *storage.L3_Engine, port: u16) !void {
        const config = NetConfig.load();
        const address = std.net.Address.initIp4(.{ 0, 0, 0, 0 }, port);
        var server = try address.listen(.{ .reuse_address = true });
        defer server.deinit();

        std.debug.print("[L4] Node Online | Mode: SHA-512 + SALT | Port: {d}\n", .{port});

        while (true) {
            var conn = try server.accept();
            defer conn.stream.close();

            var reader = conn.stream.reader();
            
            var received_hash: [64]u8 = undefined;
            _ = try reader.readAll(&received_hash);

            if (!std.mem.eql(u8, &received_hash, &config.key_hash)) {
                std.debug.print("[SECURITY] Invalid SHA-512 Hash. Blocked.\n", .{});
                continue;
            }

            const raw_data = try reader.readAllAlloc(self.allocator, 1024 * 1024);
            defer self.allocator.free(raw_data);

            try engine.writeRawRecord(raw_data);
            std.debug.print("[L4] Auth Success. Shard Written.\n", .{});
        }
    }

    pub fn broadcast(self: *NetNode, target_ip: []const u8, port: u16, shard_path: []const u8, user_key: []const u8) !void {
        const file = try std.fs.cwd().openFile(shard_path, .{});
        defer file.close();
        const data = try file.readToEndAlloc(self.allocator, 1024 * 1024);
        defer self.allocator.free(data);

        var key_hash: [64]u8 = undefined;
        var hasher = std.crypto.hash.sha2.Sha512.init(.{});
        hasher.update(user_key);
        hasher.update(SALT);
        hasher.final(&key_hash);

        const address = try std.net.Address.parseIp(target_ip, port);
        var stream = try std.net.tcpConnectToAddress(address);
        defer stream.close();

        try stream.writer().writeAll(&key_hash);
        try stream.writer().writeAll(data);
        std.debug.print("[L4] Broadcast (SHA-512) Success.\n", .{});
    }
};
