const std = @import("std");
const synapse_flow = @import("synapse_flow.zig");

pub const BinExporter = struct {
    pub fn exportBinary(flow: *synapse_flow.FlowManager, output_path: []const u8) !void {
        const file = try std.fs.cwd().createFile(output_path, .{});
        defer file.close();

        var writer = file.writer();
        
        // სათაური (Header) - SHD სისტემური იდენტიფიკატორი
        try writer.writeAll("SHD\x01"); // Magic bytes + Version

        var it = flow.reserved_cells.iterator();
        while (it.next()) |entry| {
            const addr = entry.key_ptr.*;
            // ვწერთ მისამართს (8 ბაიტი) და მნიშვნელობას (1 ბაიტი)
            try writer.writeInt(u64, @intCast(addr), .little);
            try writer.writeByte(0xFF); // ნეირონის აქტივაციის კოდი
        }
    }
};
