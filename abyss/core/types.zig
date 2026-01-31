const std = @import("std");

pub const Command = enum {
    print,
    exit,
    store,
    load,
    add,
    if_eq,
    label,
    jump,
    port_in,   // Hardware Read
    port_out,  // Hardware Write
    unknown,
};

pub const ShdMapEntry = struct {
    file_name: []const u8,
    level: ShdLevel,
    purpose: []const u8,
    origin: []const u8,
    status: []const u8,
};

pub const ShdLevel = enum { L0, L1, L2, L3, L4 };
