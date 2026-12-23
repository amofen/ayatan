const std = @import("std");

pub const fissures_url = "https://api.warframestat.us/pc/fissures";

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
        .allocate = .alloc_always,
    });
}

pub fn fetchFissures(
    allocator: std.mem.Allocator,
    io: std.Io,
) !std.json.Parsed([]const Fissure) {
    var client: std.http.Client = .{
        .allocator = allocator,
        .io = io,
    };
    defer client.deinit();

    var body: std.Io.Writer.Allocating = .init(allocator);
    defer body.deinit();

    const response = try client.fetch(.{
        .location = .{ .url = fissures_url },
        .method = .GET,
        .response_writer = &body.writer,
        .extra_headers = &.{
            .{ .name = "User-Agent", .value = "ayatan/0.1.0" },
        },
    });

    if (response.status != .ok) {
        return error.HttpRequestFailed;
    }

    return parseFissures(allocator, body.written());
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
