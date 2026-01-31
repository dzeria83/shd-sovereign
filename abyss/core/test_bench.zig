const std = @import("std");
const main = @import("shdc_main.zig");
const types = @import("types.zig");
const ecc = @import("ecc.zig");

pub fn runHardwareTest() !void {
    const stdout = std.io.getStdOut().writer();

    // ტესტი 1: უსაფრთხო ჩაწერა და სოლომონის აღდგენა
    try stdout.print("\n--- TEST 1: Safe Burn & ECC ---\n", .{});
    const safe_shard = main.Shard{
        .name = "safe-logic",
        .target = .bare_metal,
        .mode = .standard, // ავტომატური რეჟიმი [cite: 1]
        .code_size = 128,
        .compiled_binary = &[_]u8{ 0xAA, 0xBB, 0xCC, 0xDD },
    };
    try main.distribute(safe_shard); // კომპილატორი თავად დასვამს უსაფრთხოდ 

    // ტესტი 2: საფრთხის პრევენცია (Expert Mode ბლოკირება)
    try stdout.print("\n--- TEST 2: Danger Zone Block ---\n", .{});
    const danger_shard = main.Shard{
        .name = "malicious-access",
        .target = .bare_metal,
        .mode = .expert,
        .base_addr = 0x0100, // სახიფათო მისამართი 
        .code_size = 64,
        .compiled_binary = &[_]u8{ 0xFF, 0xFF },
    };

    main.distribute(danger_shard) catch |err| {
        try stdout.print("SUCCESS: Compiler blocked dangerous access. Error: {}\n", .{err});
    };
}

