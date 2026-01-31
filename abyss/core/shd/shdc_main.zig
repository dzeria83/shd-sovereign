const std = @import("std");
const parser = @import("parser.zig");
const verify = @import("verify.zig");
const emitter = @import("emitter.zig");
const types = @import("types.zig");

const Color = struct {
    const reset = "\x1b[0m";
    const bold = "\x1b[1m";
    const green = "\x1b[32m";
    const yellow = "\x1b[33m";
    const grey = "\x1b[90m";
    const dim = "\x1b[2m";
};

const TreeChar = struct {
    const branch = "├── ";
    const last_branch = "└── ";
};

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var args = try std.process.argsWithAllocator(allocator);
    defer args.deinit();
    _ = args.next(); 

    const command = args.next() orelse "build";
    const target = args.next() orelse "main.shd";

    if (std.mem.eql(u8, command, "build")) {
        try runBuildSequence(allocator, target, "main_bin");
    }
}

fn runBuildSequence(allocator: std.mem.Allocator, target: []const u8, out_name: []const u8) !void {
    const content = try std.fs.cwd().readFileAlloc(allocator, target, 1024 * 64);
    defer allocator.free(content);

    var entries = try parser.parseGlobalMap(allocator, content);
    defer {
        for (entries.items) |e| {
            allocator.free(e.file_name);
            allocator.free(e.purpose);
        }
        entries.deinit();
    }

    try verify.verifyIntegrity(entries.items);

    // Rust style header
    std.debug.print("\n{s}Compiling{s} shdc v0.1.0\n", .{ Color.bold, Color.reset });
    std.debug.print("{s}   Compiling{s} shd-map-parser v0.1.0\n\n", .{ Color.grey, Color.reset });

    // ანიმაციური ხე
    try animateTreeBuild(entries.items);

    std.debug.print("\n{s}    Finished{s} dev [unoptimized] target(s) in 0.45s\n", .{ 
        Color.green ++ Color.bold, Color.reset 
    });
    
    var emit = emitter.Emitter.init(allocator);
    try emit.generateNative(entries.items, out_name);
}

fn animateTreeBuild(entries: []const types.ShdMapEntry) !void {
    const total = entries.len;
    for (entries, 0..) |entry, idx| {
        const is_last = idx == total - 1;
        const branch = if (is_last) TreeChar.last_branch else TreeChar.branch;

        // 1. PENDING (ყვითელი)
        std.debug.print("\r{s}   {} / {} {s}{s}{s}{s:<20}{s} {s}[PENDING]{s}", .{
            Color.grey, idx + 1, total, Color.yellow, Color.bold, branch,
            entry.file_name, Color.reset, Color.yellow ++ Color.dim, Color.reset,
        });

        std.time.sleep(80 * std.time.ns_per_ms);

        // 2. OK (მწვანე) - ხაზის გადაწერა
        std.debug.print("\r{s}   {} / {} {s}{s}{s}{s:<20}{s} {s}[OK]{s}      \n", .{
            Color.grey, idx + 1, total, Color.green, Color.bold, branch,
            entry.file_name, Color.reset, Color.green ++ Color.dim, Color.reset,
        });
    }
}
