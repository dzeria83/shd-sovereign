const std = @import("std");

pub fn startLiveMonitor(allocator: std.mem.Allocator) !void {
    _ = allocator; 
    const stdout = std.io.getStdOut().writer();
    
    try stdout.print("\x1b[2J\x1b[H", .{}); 
    try stdout.print("\x1b[32;1m🖥️  SHD LIVE MONITOR ACTIVE\x1b[0m\n", .{});
    try stdout.print("-----------------------------------\n", .{});

    while (true) {
        try stdout.print("\x1b[H", .{}); 
        try stdout.print("\n\x1b[36mSTACK ANATOMY:\x1b[0m\n", .{});
        try stdout.print("  [0x001] -> 0x0000000A (10)\n", .{});
        try stdout.print("  [0x002] -> 0x00000014 (20)\n", .{});
        
        try stdout.print("\n\x1b[33mREGISTERS:\x1b[0m\n", .{});
        try stdout.print("  RAX: 0x0000001E | RBX: 0x0000000A\n", .{});
        try stdout.print("  RIP: 0x00004005 (Next: @shd exit)\n", .{});
        
        std.time.sleep(100 * std.time.ns_per_ms);
    }
}
