const std = @import("std");
const synapse_flow = @import("synapse_flow.zig");

pub const NeuronParser = struct {
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) NeuronParser {
        return NeuronParser{ .allocator = allocator };
    }

    pub fn parse(self: NeuronParser, flow: *synapse_flow.FlowManager, path: []const u8) !void {
        const content = try std.fs.cwd().readFileAlloc(self.allocator, path, 4096);
        defer self.allocator.free(content);

        var it = std.mem.tokenizeAny(u8, content, " \n\r\t:,(){}");
        while (it.next()) |token| {
            if (std.mem.eql(u8, token, "target")) {
                if (it.next()) |addr_str| {
                    // Hex მისამართის პარსინგი (0x...)
                    const addr = try std.fmt.parseInt(usize, addr_str[2..], 16);
                    try flow.shard_write(addr, 0xFF);
                }
            }
        }
    }
};
