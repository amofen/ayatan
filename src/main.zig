const std = @import("std");
const core = @import("core");

const sample_fissures_json =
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
    \\    "expired": false
    \\  },
    \\  {
    \\    "id": "6765def456",
    \\    "node": "Ukko (Void)",
    \\    "missionType": "Capture",
    \\    "enemy": "Orokin",
    \\    "tier": "Neo",
    \\    "tierNum": 3,
    \\    "expiry": "2026-12-22T01:15:00.000Z",
    \\    "isStorm": false,
    \\    "isHard": true,
    \\    "expired": false
    \\  }
    \\]
;

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    const parsed = try core.worldstate.parseFissures(gpa, sample_fissures_json);
    defer parsed.deinit();

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    try stdout.print("Active Void Fissures (M0 sample): {d}\n", .{parsed.value.len});
    for (parsed.value) |fissure| {
        const mode: []const u8 = if (fissure.isHard) "SP" else "Normal";
        try stdout.print("- [{s} | {s}] {s} ({s}) - ends {s}\n", .{
            fissure.tier,
            mode,
            fissure.node,
            fissure.missionType,
            fissure.expiry,
        });
    }

    try stdout.flush();
}
