const std = @import("std");
const origin = @import("origin.zig");
const synapse_flow = @import("synapse_flow.zig");
const neuron_parser = @import("neuron_parser.zig");
const bin_exporter = @import("shd_bin_exporter.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var args = try std.process.argsWithAllocator(allocator);
    defer args.deinit();
    _ = args.next(); 
    const command = args.next() orelse "help";

    const config = try origin.ProjectConfig.load(allocator);
    defer config.deinit(); 

    var flow = synapse_flow.FlowManager.init(allocator, config.level, config.translator_active);
    defer flow.deinit();

    if (std.mem.eql(u8, command, "build")) {
        const stdout = std.io.getStdOut().writer();
        
        try stdout.print("\x1b[35;1m[SHD PRESIDENT]\x1b[0m Starting Executive Audit...\n", .{});
        
        // ფუნქციის გამოძახება
        try compileShdFiles(allocator, &flow);

        flow.requestAccess() catch |err| {
            try stdout.print("\n\x1b[41;1m VETO \x1b[0m Security Access Refused: {any}\n", .{err});
            std.process.exit(1);
        };

        try std.fs.cwd().makePath("shd-out/bin") catch {};
        const out_path = "shd-out/bin/project.shdb";
        try bin_exporter.BinExporter.exportBinary(&flow, out_path);

        const hash = try calculateIntegrity(allocator, out_path);
        
        try stdout.print("\x1b[32;1m✅ LAW APPROVED.\x1b[0m Seal: {x}\n", .{hash});

    } else if (std.mem.eql(u8, command, "run")) {
        // აქ შეგიძლია ჩასვა runBinary-ს ლოგიკა
        std.debug.print("Execute shd run to activate the grid.\n", .{});
    } else {
        std.debug.print("Usage: shd build | shd run\n", .{});
    }
}

// აუცილებელი ფუნქციები main-ის გარეთ:

fn compileShdFiles(allocator: std.mem.Allocator, flow: *synapse_flow.FlowManager) !void {
    var dir = try std.fs.cwd().openDir("abyss", .{ .iterate = true });
    var iter = dir.iterate();
    var parser = neuron_parser.NeuronParser.init(allocator);

    while (try iter.next()) |entry| {
        if (entry.kind == .file and std.mem.endsWith(u8, entry.name, ".shd")) {
            const full_path = try std.fs.path.join(allocator, &[_][]const u8{ "abyss", entry.name });
            defer allocator.free(full_path);
            try parser.parse(flow, full_path);
        }
    }
}

fn calculateIntegrity(allocator: std.mem.Allocator, path: []const u8) !u64 {
    const file = try std.fs.cwd().openFile(path, .{});
    defer file.close();
    const content = try file.readToEndAlloc(allocator, 1024 * 1024);
    defer allocator.free(content);
    return std.hash.Wyhash.hash(0, content);
}
