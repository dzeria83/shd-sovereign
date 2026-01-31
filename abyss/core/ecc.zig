const std = @import("std");

pub const RS_Block = struct {
    data_len: usize,
    parity_len: usize,

    // მონაცემების და პარიტეტის ბუფერის მიღება და შევსება
    pub fn encode(self: RS_Block, data: []const u8, parity: []u8) !void {
        if (data.len != self.data_len or parity.len != self.parity_len) return error.InvalidBlockSize;
        
        // მარტივი XOR პარიტეტი (L0 დონე)
        for (parity, 0..) |*p, i| {
            p.* = 0;
            if (i < data.len) p.* ^= data[i];
        }
    }

    pub fn heal(self: RS_Block, block: []u8) !usize {
        const data = block[0..self.data_len];
        const parity = block[self.data_len .. self.data_len + self.parity_len];
        var corrected: usize = 0;

        for (parity, 0..) |p, i| {
            if (i < data.len and data[i] == 0xFF) { // დაზიანების აღმოჩენა
                data[i] = p;
                corrected += 1;
            }
        }
        return corrected;
    }
};
