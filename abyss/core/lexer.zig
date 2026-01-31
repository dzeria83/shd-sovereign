const std = @import("std");

pub const TokenType = enum {
    h_store,    // !!
    redirect,   // ->
    fetch,      // @
    identifier,
    number,
    eof,
    invalid,
};

pub const Token = struct {
    type: TokenType,
    value: []const u8,
};

pub const Lexer = struct {
    buffer: []const u8,
    pos: usize,

    pub fn init(buffer: []const u8) Lexer {
        return Lexer{ .buffer = buffer, .pos = 0 };
    }

    pub fn nextToken(self: *Lexer) Token {
        self.skipWhitespace();
        if (self.pos >= self.buffer.len) return Token{ .type = .eof, .value = "" };

        const current = self.buffer[self.pos];

        // !! ოპერატორის ამოცნობა
        if (current == '!' and self.peek() == '!') {
            self.pos += 2;
            return Token{ .type = .h_store, .value = "!!" };
        }

        // -> ოპერატორის ამოცნობა
        if (current == '-' and self.peek() == '>') {
            self.pos += 2;
            return Token{ .type = .redirect, .value = "->" };
        }

        self.pos += 1;
        return Token{ .type = .invalid, .value = "unknown" };
    }

    fn peek(self: *Lexer) u8 {
        if (self.pos + 1 >= self.buffer.len) return 0;
        return self.buffer[self.pos + 1];
    }

    fn skipWhitespace(self: *Lexer) void {
        while (self.pos < self.buffer.len and std.ascii.isWhitespace(self.buffer[self.pos])) {
            self.pos += 1;
        }
    }
};
