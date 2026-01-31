const std = @import("std");

pub const ShardNode = union(enum) {
    exit_call: u32,
    print_call: []const u8,
    // აქ დაემატება სხვა მაღალი დონის ბრძანებები
};

pub const Frontend = struct {
    pub fn translate(line: []const u8) ?ShardNode {
        if (std.mem.startsWith(u8, line, "iron.exit(")) {
            // პრიმიტიული პარსინგი iron.exit(60) -> 60
            const start = std.mem.indexOf(u8, line, "(").? + 1;
            const end = std.mem.indexOf(u8, line, ")").?;
            const val = std.fmt.parseInt(u32, line[start..end], 10) catch 0;
            return .{ .exit_call = val };
        }
        return null;
    }
};

