const std = @import("std");
const synapse_flow = @import("synapse_flow.zig");

pub const NeuronParser = struct {
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) NeuronParser {
        return NeuronParser{
            .allocator = allocator,
        };
    }

    pub fn parse(self: *NeuronParser, flow: *synapse_flow.FlowManager, path: []const u8) !void {
        const file = try std.fs.cwd().openFile(path, .{});
        defer file.close();

        const content = try file.readToEndAlloc(self.allocator, 1024 * 1024);
        defer self.allocator.free(content);

        var line: usize = 1;
        var column: usize = 1;

        // ვალიდაცია და ტოკენიზაცია
        var it = std.mem.tokenizeAny(u8, content, " \n\r\t(){},;");
        
        for (content) |char| {
            if (char == '\n') {
                line += 1;
                column = 1;
            } else {
                column += 1;
            }
            if (char == '!') return error.InvalidSyntax;
        }

        while (it.next()) |token| {
            if (std.mem.eql(u8, token, "pulse") or std.mem.eql(u8, token, "neuron")) {
                const name = it.next() orelse continue;
                try flow.registerNeuron(name); 
            }
        }
    }
};
