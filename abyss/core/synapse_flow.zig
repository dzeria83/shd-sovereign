const std = @import("std");

pub const FlowManager = struct {
    allocator: std.mem.Allocator,
    level: u32,
    translator_active: bool,
    reserved_cells: std.AutoHashMap(u64, bool),

    pub fn init(allocator: std.mem.Allocator, level: u32, active: bool) FlowManager {
        return FlowManager{
            .allocator = allocator,
            .level = level,
            .translator_active = active,
            .reserved_cells = std.AutoHashMap(u64, bool).init(allocator),
        };
    }

    pub fn deinit(self: *FlowManager) void {
        self.reserved_cells.deinit();
    }

    pub fn registerNeuron(self: *FlowManager, name: []const u8) !void {
        // მარტივი ჰეშირება მისამართისთვის
        var hasher = std.hash.Wyhash.init(0);
        hasher.update(name);
        const addr = hasher.final();
        
        // დონის ვალიდაცია: L1 ვერ შეეხება L0-ს
        if (self.level > 0 and addr < 0x1000) return error.AccessDenied;

        try self.reserved_cells.put(addr, true);
    }

    pub fn requestAccess(self: *FlowManager) !void {
        _ = self;
    }
};
