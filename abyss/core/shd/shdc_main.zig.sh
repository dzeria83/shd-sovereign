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

    std.debug.print("\n{s}Compiling{s} shdc v0.1.0\n", .{ Color.bold, Color.reset });
    std.debug.print("{s}   Compiling{s} shd-map-parser v0.1.0\n\n", .{ Color.grey, Color.reset });

    try animateTreeBuild(entries.items);

    std.debug.print("\n{s}    Finished{s} dev [unoptimized + debuginfo] target(s) in 0.45s\n", .{ 
        Color.green ++ Color.bold, Color.reset 
    });
    
    var emit = emitter.Emitter.init(allocator);
    try emit.generateNative(entries.items, out_name);
}

fn animateTreeBuild(entries: []const types.ShdMapEntry) !void {
    const total = entries.len;
    const spinner = [_][]const u8{ "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" };
    var timer = try std.time.Timer.start();
    
    for (entries, 0..) |entry, idx| {
        const is_last = idx == total - 1;
        const branch = if (is_last) TreeChar.last_branch else TreeChar.branch;
        const current = idx + 1;
        
        // Building phase with spinner
        const build_time_ms = 100 + @as(u64, @mod(std.hash.Fnv1a_64.hash(entry.file_name), 150));
        const steps = 12;
        const sleep_per_step = build_time_ms / steps;
        
        var step: usize = 0;
        while (step < steps) : (step += 1) {
            const spin_char = spinner[step % spinner.len];
            const elapsed_sec = @as(f64, @floatFromInt(timer.read())) / std.time.ns_per_s;
            
            // Modern format: "⠋ Compiling package v0.1.0 (file.shd)"
            std.debug.print("\r{s}   {s}{s}{s} {s}Compiling{s} {s}{s}{s} {s}({}/{}s){s}", .{
                Color.grey,
                Color.yellow, spin_char, Color.reset,
                Color.bold, Color.reset,
                Color.cyan ++ Color.bold, entry.file_name, Color.reset,
                Color.grey, current, total, Color.reset,
            });
            
            // Flush stdout for smooth animation
            const stdout = std.io.getStdOut();
            var buf_writer = std.io.bufferedWriter(stdout.writer());
            try buf_writer.flush();
            
            std.time.sleep(sleep_per_step * std.time.ns_per_ms);
        }
        
        // Completed: Checkmark + grey text
        const final_elapsed = @as(f64, @floatFromInt(timer.read())) / std.time.ns_per_s;
        std.debug.print("\r{s}   {s}✓{s} {s}Compiled{s} {s}{s}{s} {s}@ {:.2}s{s}     \n", .{
            Color.grey,
            Color.green ++ Color.bold, Color.reset,
            Color.dim, Color.reset,
            Color.white ++ Color.bold, entry.file_name, Color.reset,
            Color.grey, final_elapsed, Color.reset,
        });
    }
}
