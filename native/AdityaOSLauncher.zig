// Optional Zig launcher; production packages share the PowerShell setup engine.
const std = @import("std");

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    const exe = try std.fs.selfExePathAlloc(allocator);
    defer allocator.free(exe);
    const dir = std.fs.path.dirname(exe) orelse return error.InvalidExecutablePath;
    const script = try std.fs.path.join(allocator, &.{ dir, "AdityaOS.Setup.ps1" });
    defer allocator.free(script);
    var child = std.process.Child.init(&.{
        "powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", script,
    }, allocator);
    try child.spawn();
    const result = try child.wait();
    if (result.Exited != 0) return error.SetupFailed;
}
