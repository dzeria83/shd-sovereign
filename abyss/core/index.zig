const std = @import("std");

pub const IndexEntry = struct {
    id: u64,
    path_len: u32,
    path: []const u8,
    checksum: u32,
};

pub const ShdIndex = struct {
    allocator: std.mem.Allocator,
    entries: std.ArrayList(IndexEntry),

    pub fn init(allocator: std.mem.Allocator) ShdIndex {
        var self = ShdIndex{
            .allocator = allocator,
            .entries = std.ArrayList(IndexEntry).init(allocator),
        };
        self.loadFromFile() catch {};
        return self;
    }

    pub fn register(self: *ShdIndex, id: u64, path: []const u8, checksum: u32) !void {
        // დუბლიკატების თავიდან აცილება
        for (self.entries.items) |entry| {
            if (std.mem.eql(u8, entry.path, path)) return;
        }

        const path_copy = try self.allocator.dupe(u8, path);
        try self.entries.append(.{ 
            .id = id, 
            .path_len = @as(u32, @intCast(path.len)),
            .path = path_copy, 
            .checksum = checksum 
        });
        try self.saveToFile();
    }

    pub fn syncWithDisk(self: *ShdIndex) !void {
        var dir = try std.fs.cwd().openDir(".", .{ .iterate = true });
        var iter = dir.iterate();

        while (try iter.next()) |entry| {
            if (entry.kind == .file and std.mem.startsWith(u8, entry.name, "shard_") and std.mem.endsWith(u8, entry.name, ".bin")) {
                const id_str = entry.name[6 .. entry.name.len - 4];
                const id = std.fmt.parseInt(u64, id_str, 10) catch continue;

                const file = try std.fs.cwd().openFile(entry.name, .{});
                defer file.close();
                const size = (try file.stat()).size;
                if (size < 4) continue;

                try file.seekFromEnd(-4);
                var ck_buf: [4]u8 = undefined;
                _ = try file.readAll(&ck_buf);
                const checksum = std.mem.readInt(u32, &ck_buf, .little);

                try self.register(id, entry.name, checksum);
            }
        }
    }

    pub fn saveToFile(self: *ShdIndex) !void {
        const file = try std.fs.cwd().createFile("index.shd", .{});
        defer file.close();
        const writer = file.writer();
        for (self.entries.items) |entry| {
            try writer.writeInt(u64, entry.id, .little);
            try writer.writeInt(u32, entry.path_len, .little);
            try writer.writeAll(entry.path);
            try writer.writeInt(u32, entry.checksum, .little);
        }
    }

    pub fn loadFromFile(self: *ShdIndex) !void {
        const file = std.fs.cwd().openFile("index.shd", .{}) catch return;
        defer file.close();
        const reader = file.reader();
        while (true) {
            const id = reader.readInt(u64, .little) catch break;
            const path_len = try reader.readInt(u32, .little);
            const path = try self.allocator.alloc(u8, path_len);
            try reader.readNoEof(path);
            const checksum = try reader.readInt(u32, .little);
            try self.entries.append(.{ .id = id, .path_len = path_len, .path = path, .checksum = checksum });
        }
    }

    pub fn deinit(self: *ShdIndex) void {
        for (self.entries.items) |entry| self.allocator.free(entry.path);
        self.entries.deinit();
    }
};
