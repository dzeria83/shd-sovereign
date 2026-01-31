const std = @import("std");

pub const Synapse = struct {
    name: []const u8,
    address: usize,
    strength: u8, // რამდენად ხშირად გამოიყენება კავშირი

    pub fn connect(self: Synapse, target_address: usize) void {
        // დინამიური მისამართის გადაწერა მეხსიერებაში
        const ptr: *usize = @ptrFromInt(self.address);
        ptr.* = target_address;
    }
};
