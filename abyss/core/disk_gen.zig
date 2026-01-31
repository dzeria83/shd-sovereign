const std = @import("std");

pub fn createBootImage(allocator: std.mem.Allocator, binary_path: []const u8) !void {
    const out_file = try std.fs.cwd().createFile("shd_os.img", .{});
    defer out_file.close();

    // 1. ვქმნით 1.44MB ცარიელ ადგილს (Floppy Image)
    const img_size = 1440 * 1024;
    try out_file.setEndPos(img_size);

    // 2. ვკითხულობთ კომპილირებულ ბინარულს
    const bin_data = try std.fs.cwd().readFileAlloc(allocator, binary_path, 512);
    defer allocator.free(bin_data);

    // 3. ვწერთ ბინარულს პირველ სექტორში
    try out_file.pwriteAll(bin_data, 0);

    // 4. ვამატებთ Boot Signature-ს (0x55AA) 510-ე ბაიტზე
    try out_file.pwriteAll(&[_]u8{ 0x55, 0xAA }, 510);
    
    std.debug.print("\x1b[32m✅ Boot image created: shd_os.img\x1b[0m\n", .{});
}
