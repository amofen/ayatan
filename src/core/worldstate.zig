const std = @import("std");

pub const Fissure = struct {
    id: []const u8,
    node: []const u8,
    missionType: []const u8,
    enemy: []const u8,
    tier: []const u8,
    tierNum: u8,
    expiry: []const u8,
    isStorm: bool = false,
    isHard: bool = false,
    expired: bool = false,
};

pub fn parseFissures(
    allocator: std.mem.Allocator,
    json_bytes: []const u8,
) !std.json.Parsed([]const Fissure) {
    return std.json.parseFromSlice([]const Fissure, allocator, json_bytes, .{
        .ignore_unknown_fields = true,
    });
}

test "parseFissures decodes sample payload and ignores unknown fields" {
    const sample =
        \\[
        \\  {
        \\    "id": "6765abc123",
        \\    "node": "Hepit (Void)",
        \\    "missionType": "Capture",
        \\    "enemy": "Orokin",
        \\    "tier": "Lith",
        \\    "tierNum": 1,
        \\    "expiry": "2026-12-22T01:00:00.000Z",
        \\    "isStorm": false,
        \\    "isHard": false,
        \\    "expired": false,
        \\    "extraFieldIgnored": "ok"
        \\  }
        \\]
    ;

    const parsed = try parseFissures(std.testing.allocator, sample);
    defer parsed.deinit();

    try std.testing.expectEqual(@as(usize, 1), parsed.value.len);
    const fissure = parsed.value[0];
    try std.testing.expectEqualStrings("Lith", fissure.tier);
    try std.testing.expectEqualStrings("Hepit (Void)", fissure.node);
    try std.testing.expectEqualStrings("Capture", fissure.missionType);
    try std.testing.expectEqual(@as(u8, 1), fissure.tierNum);
    try std.testing.expect(!fissure.isHard);
}
