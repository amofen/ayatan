const std = @import("std");
const core = @import("core");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    const parsed = try core.worldstate.fetchFissures(gpa, io);
    defer parsed.deinit();

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    try stdout.print("Active Void Fissures: {d}\n", .{parsed.value.len});
    for (parsed.value) |fissure| {
        if (fissure.expired) continue;

        const mode: []const u8 = if (fissure.isHard) "SP" else if (fissure.isStorm) "Storm" else "Normal";
        try stdout.print("- [{s:<6} | {s:<6}] {s} ({s}) - ends {s}\n", .{
            fissure.tier,
            mode,
            fissure.node,
            fissure.missionType,
            fissure.expiry,
        });
    }

    try stdout.flush();
}
