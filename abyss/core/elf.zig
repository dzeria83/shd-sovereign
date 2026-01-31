const std = @import("std");

pub const ELF64_Header = extern struct {
    ident: [16]u8 = [_]u8{ 0x7F, 'E', 'L', 'F', 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    type: u16 = 2,
    machine: u16 = 62,
    version: u32 = 1,
    entry: u64 = 0x400078, // Header (64) + P_Header (56) = 120 (0x78)
    phoff: u64 = 64,
    shoff: u64 = 0,
    flags: u32 = 0,
    ehsize: u16 = 64,
    phentsize: u16 = 56,
    phnum: u16 = 1,
    shentsize: u16 = 64,
    shnum: u16 = 0,
    shstrndx: u16 = 0,
};

pub const ProgramHeader = extern struct {
    type: u32 = 1,
    flags: u32 = 7, // R+W+X
    offset: u64 = 0,
    vaddr: u64 = 0x400000,
    paddr: u64 = 0x400000,
    filesz: u64,
    memsz: u64,
    p_align: u64 = 0x1000,
};
