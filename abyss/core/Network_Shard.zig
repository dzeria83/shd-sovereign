const std = @import("std");
const retrans = @import("Retranslator.zig");

pub const BillingAgent = struct {
    vault_id: []const u8 = "BJUSER-9NHC8AGT", 
    pulse_count: u64 = 0,
    donation_pulses: u64 = 0, // შემოწირული პულსების მრიცხველი
    price_per_million: f64 = 0.05, 

    pub fn track(self: *BillingAgent, count: u64) void {
        self.pulse_count += count;
    }

    // 🎁 შემოწირულობის აღრიცხვა
    pub fn donate(self: *BillingAgent, count: u64) void {
        self.donation_pulses += count;
        std.debug.print("\n🌟 DONATION RECEIVED at Vault: {s}\n", .{self.vault_id});
    }

    pub fn generateInvoice(self: BillingAgent) void {
        const usage_total = (@as(f64, @floatFromInt(self.pulse_count)) / 1_000_000.0) * self.price_per_million;
        const donation_total = (@as(f64, @floatFromInt(self.donation_pulses)) / 1_000_000.0) * self.price_per_million;
        
        std.debug.print("\n💳 SOVEREIGN FINANCIAL REPORT\n", .{});
        std.debug.print("   Vault ID: {s}\n", .{self.vault_id});
        std.debug.print("   Usage:    ${d:.6}\n", .{usage_total});
        std.debug.print("   Donated:  ${d:.6}\n", .{donation_total});
        std.debug.print("   Total:    ${d:.6}\n", .{usage_total + donation_total});
    }
};

pub const NetworkShard = struct {
    sock: std.posix.socket_t,
    allocator: std.mem.Allocator,
    billing: BillingAgent,

    pub fn init(allocator: std.mem.Allocator, port: u16) !NetworkShard {
        const sock = try std.posix.socket(std.posix.AF.INET, std.posix.SOCK.DGRAM, 0); [cite: 262]
        const addr = try std.net.Address.parseIp("0.0.0.0", port); [cite: 263]
        try std.posix.bind(sock, &addr.any, addr.getOsAddrLen()); [cite: 263]
        
        return .{ 
            .sock = sock, 
            .allocator = allocator,
            .billing = BillingAgent{}, 
        }; [cite: 264]
    }

    // 🚀 ავტომატური გაგზავნა სისტემური ანაბეჭდით
    pub fn sendSovereignPulse(self: NetworkShard, addr: u64, state: u8, target: std.net.Address) !void {
        var packet: [73]u8 = undefined;
        std.mem.writeInt(u64, packet[0..8], addr, .little);
        packet[8] = state;

        // სისტემური ანაბეჭდის შექმნა (SHA-512)
        var h = std.crypto.hash.sha2.Sha512.init(.{});
        h.update(packet[0..9]);
        h.final(packet[9..73]);

        _ = try std.posix.sendto(self.sock, &packet, 0, &target.any, target.getOsAddrLen());
    }

    pub fn listen(self: *NetworkShard, rt: retrans.Retranslator) !void {
        var buf: [73]u8 = undefined;
        std.debug.print("📡 Node Online. Payout Target: {s}\n", .{self.billing.vault_id}); [cite: 266]
        
        while (true) {
            _ = try std.posix.recvfrom(self.sock, &buf, 0, null, null); [cite: 266]
            
            // ავტომატური ვალიდაცია
            var h = std.crypto.hash.sha2.Sha512.init(.{});
            h.update(buf[0..9]);
            var computed_hash: [64]u8 = undefined;
            h.final(&computed_hash);

            if (!std.mem.eql(u8, &computed_hash, buf[9..73])) continue; 

            // დარიცხვა BJUSER-9NHC8AGT ანგარიშზე
            self.billing.track(1);

            const addr = std.mem.readInt(u64, buf[0..8], .little); 
            rt.translate(addr, buf[8]); 
        }
    }
};
