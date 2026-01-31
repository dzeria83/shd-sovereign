const std = @import("std");

pub fn emitDiagnostic(file: []const u8, line_num: usize, col: usize, source: []const u8, msg: []const u8) void {
    std.debug.print("\n\x1b[31;1merror\x1b[0m: {s}\n", .{msg});
    std.debug.print("\x1b[36m  -->\x1b[0m {s}:{d}:{d}\n", .{file, line_num, col});
    std.debug.print("\x1b[36m   |\x1b[0m\n\x1b[36m{d: >3} |\x1b[0m {s}\n", .{line_num, source});
    std.debug.print("\x1b[36m   | \x1b[31m^--- აქ არის დარღვევა\x1b[0m\n", .{});
}

pub fn validateSpacing(content: []const u8, file_name: []const u8) !void {
    var lines = std.mem.split(u8, content, "\n");
    var line_idx: usize = 1;
    var last_was_bracket = false;
    var empty_count: usize = 0;

    while (lines.next()) |line| : (line_idx += 1) {
        const trimmed = std.mem.trim(u8, line, " \t\r");
        if (trimmed.len == 0) { 
            if (last_was_bracket) empty_count += 1; 
            continue; 
        }
        if (std.mem.startsWith(u8, trimmed, "@shd action")) {
            if (last_was_bracket and empty_count != 1) {
                emitDiagnostic(file_name, line_idx, 1, trimmed, "არასწორი დაშორება");
                return error.StrictSpacingViolation;
            }
            empty_count = 0;
        }
        last_was_bracket = std.mem.endsWith(u8, trimmed, "}");
    }
}
