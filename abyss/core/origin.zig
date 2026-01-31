const std = @import("std");

pub const ProjectConfig = struct {
    name: []const u8,
    level: f32,
    translator_active: bool,
    raw_content: []const u8,
    allocator: std.mem.Allocator,

    pub fn load(allocator: std.mem.Allocator) !ProjectConfig {
        const file_content = try std.fs.cwd().readFileAlloc(allocator, "origin.shd", 4096);
        
        var level: f32 = 1.0;
        var translator_active: bool = false;
        
        var it = std.mem.tokenizeAny(u8, file_content, " \n\r\t:");
        while (it.next()) |token| {
            if (std.mem.eql(u8, token, "level")) {
                if (it.next()) |val| {
                    level = std.fmt.parseFloat(f32, val) catch 1.0;
                }
            } else if (std.mem.eql(u8, token, "translator")) {
                if (it.next()) |val| {
                    if (std.mem.eql(u8, val, "strict")) translator_active = true;
                }
            }
        }
        
        return ProjectConfig{
            .name = "neuro_link",
            .level = level,
            .translator_active = translator_active,
            .raw_content = file_content,
            .allocator = allocator,
        };
    }

    pub fn deinit(self: ProjectConfig) void {
        self.allocator.free(self.raw_content);
    }
};

pub const UI = struct {
    pub fn getColor(level: f32) []const u8 {
        if (level <= 0.01) return "\x1b[38;2;128;0;0m"; 
        return "\x1b[32m";
    }
    pub fn reset() []const u8 { return "\x1b[0m"; }
};
