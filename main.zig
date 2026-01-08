const std = @import("std");

pub fn main() !void {
    // 1. Setup Buffers and Interfaces
    var stdout_buf: [1024]u8 = undefined;
    var stdout_wrapper = std.fs.File.stdout().writer(&stdout_buf);
    const stdout = &stdout_wrapper.interface;

    var stdin_buf: [1024]u8 = undefined;
    var stdin_wrapper = std.fs.File.stdin().reader(&stdin_buf);
    const stdin = &stdin_wrapper.interface;

    try stdout.print("How many numbers? ", .{});
    try stdout.flush(); // Flush is required to show the text!

    // 2. Read the line directly (No 'if' needed)
    const line = try stdin.takeDelimiterExclusive('\n');

    // 3. Trim and Parse
    const trimmed = std.mem.trim(u8, line, " \r\n");
    const n = std.fmt.parseInt(u32, trimmed, 10) catch {
        try stdout.print("Invalid number input.\n", .{});
        try stdout.flush();
        return;
    };

    // 4. Fibonacci Logic
    var t1: u64 = 0;
    var t2: u64 = 1;
    try stdout.print("\nSequence: ", .{});

    var i: u32 = 0;
    while (i < n) : (i += 1) {
        try stdout.print("{d} ", .{t1});
        const next = t1 + t2;
        t1 = t2;
        t2 = next;
    }

    try stdout.print("\n", .{});
    try stdout.flush(); // Final flush to see the results
}
test "fibonacci logic check" {
    // We can test a small part of the logic here
    const n: u32 = 5;
    var t1: u64 = 0;
    var t2: u64 = 1;
    var last_val: u64 = 0;

    var i: u32 = 0;
    while (i < n) : (i += 1) {
        last_val = t1;
        const next = t1 + t2;
        t1 = t2;
        t2 = next;
    }

    // The 5th Fibonacci number (starting from 0) should be 3
    // Sequence: 0, 1, 1, 2, 3
    try std.testing.expect(last_val == 3);
}