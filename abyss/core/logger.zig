const std = @import("std");

pub fn writeLog(allocator: std.mem.Allocator, message: []const u8) !void {
    _ = allocator; // მომავალი ფაილური ლოგირებისთვის
    const stdout = std.io.getStdOut().writer();
    // ლოგი იწერება მხოლოდ დებაგ რეჟიმში, რომ არ დაანაგვიანოს სუფთა ტერმინალი
    if (false) {
        try stdout.print("[LOG]: {s}\n", .{message});
    }
}
