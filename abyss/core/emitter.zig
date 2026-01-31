const std = @import("std");
const types = @import("types.zig");
const logger = @import("logger.zig"); // ფიქსაცია: იმპორტი აკლდა

pub const Emitter = struct {
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) Emitter {
        return Emitter{ .allocator = allocator };
    }

    pub fn generateNative(self: *Emitter, entries: []const types.ShdMapEntry, out_name: []const u8) !void {
        const cpu_cores = std.Thread.getCpuCount() catch 1;
        try logger.writeLog(self.allocator, "Parallel execution started"); 

        var pool: std.Thread.Pool = undefined;
        try pool.init(.{ .allocator = self.allocator, .n_jobs = @intCast(cpu_cores) });
        defer pool.deinit();

        for (entries) |entry| {
            try pool.spawn(processShardToAsm, .{ self.allocator, entry });
        }
        try self.linkFinal(entries, out_name);
    }

    fn processShardToAsm(allocator: std.mem.Allocator, entry: types.ShdMapEntry) void {
        const asm_name = std.fmt.allocPrint(allocator, "{s}.s", .{entry.file_name}) catch return;
        defer allocator.free(asm_name);

        const file = std.fs.cwd().createFile(asm_name, .{}) catch return;
        defer file.close();

        var writer = file.writer();
        writer.print(".section .text\n.global {s}_entry\n{s}_entry:\n    nop\n    ret\n", .{entry.file_name, entry.file_name}) catch {};
    }

    fn linkFinal(self: *Emitter, entries: []const types.ShdMapEntry, out_name: []const u8) !void {
        var args = std.ArrayList([]const u8).init(self.allocator);
        defer args.deinit();

        try args.appendSlice(&[_][]const u8{ "zig", "build-exe", "-target", "x86_64-linux" });

        const entry_asm = "entry.s";
        const e_file = try std.fs.cwd().createFile(entry_asm, .{});
        try e_file.writeAll(".section .text\n.global _start\n_start:\n    mov $60, %rax\n    xor %rdi, %rdi\n    syscall\n");
        e_file.close();

        try args.append(entry_asm);
        
        // entries არის სლაისი, ამიტომ პირდაპირ ვაკეთებთ იტერაციას
        for (entries) |entry| {
            const asm_name = try std.fmt.allocPrint(self.allocator, "{s}.s", .{entry.file_name});
            try args.append(asm_name);
        }

        try args.appendSlice(&[_][]const u8{ "--name", out_name });

        var child = std.process.Child.init(args.items, self.allocator);
        try child.spawn();
        const term = try child.wait();
        
        if (term != .Exited or term.Exited != 0) {
            return error.LinkingFailed;
        }

        try std.fs.cwd().deleteFile(entry_asm);
    }
};
