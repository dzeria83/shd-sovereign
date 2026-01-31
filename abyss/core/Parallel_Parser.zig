const std = @import("std");
const synapse_flow = @import("synapse_flow.zig");
const neuron_parser = @import("neuron_parser.zig");

pub const ParallelParser = struct {
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) ParallelParser {
        return .{ .allocator = allocator };
    }

    pub fn parseAll(self: ParallelParser, flow: *synapse_flow.FlowManager, dir_path: []const u8) !void {
        var dir = try std.fs.cwd().openDir(dir_path, .{ .iterate = true });
        var iter = dir.iterate();

        // კრიტიკული სისტემებისთვის ვიყენებთ Thread Pool-ს
        var pool: std.Thread.Pool = undefined;
        try pool.init(.{ .allocator = self.allocator });
        defer pool.deinit();

        while (try iter.next()) |entry| {
            if (std.mem.endsWith(u8, entry.name, ".shd")) {
                const path = try std.fs.path.join(self.allocator, &[_][]const u8{ dir_path, entry.name });
                // აქ თითოეული ფაილი დაპარსდება ცალკე თრედში
                try pool.spawn(parseTask, .{ self.allocator, flow, path });
            }
        }
    }

    fn parseTask(allocator: std.mem.Allocator, flow: *synapse_flow.FlowManager, path: []const u8) void {
        var parser = neuron_parser.NeuronParser.init(allocator);
        parser.parse(flow, path) catch |err| {
            std.debug.print("❌ Thread Error on {s}: {any}\n", .{ path, err });
        };
        allocator.free(path);
    }
};

