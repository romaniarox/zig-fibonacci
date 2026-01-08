const std = @import("std");
const BigInt = std.math.big.int.Managed;

pub fn main() !void {
    // 1. Setup Memory Allocator
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    defer _ = gpa.deinit();

    // 2. Setup Windows Handles
    const stdout_ptr = std.os.windows.kernel32.GetStdHandle(std.os.windows.STD_OUTPUT_HANDLE).?;
    const stdin_ptr = std.os.windows.kernel32.GetStdHandle(std.os.windows.STD_INPUT_HANDLE).?;
    const stdout_file = std.fs.File{ .handle = stdout_ptr };
    const stdin_file = std.fs.File{ .handle = stdin_ptr };

    std.debug.print("Enter how many Fibonacci numbers: ", .{});

    // 3. Read User Input
    var input_buf: [128]u8 = undefined;
    const bytes_read = try stdin_file.read(&input_buf);
    const n = try std.fmt.parseInt(u64, std.mem.trim(u8, input_buf[0..bytes_read], "\r\n "), 10);

    // 4. Initialize BigInts
    var t1 = try BigInt.initSet(allocator, 1);
    var t2 = try BigInt.initSet(allocator, 1);
    var next = try BigInt.init(allocator);
    defer t1.deinit();
    defer t2.deinit();
    defer next.deinit();

    // 5. Generation Loop
    var count: u64 = 0;
    while (count < n) : (count += 1) {
        // Convert to string
        const t1_str = try t1.toString(allocator, 10, .lower);
        defer allocator.free(t1_str);

        try stdout_file.writeAll(t1_str);
        try stdout_file.writeAll("\n");

        // 6. Fibonacci Math
        // add() wants pointers to the Managed structs
        try next.add(&t1, &t2);

        // copy() wants a 'Const' type
        // we convert the Managed structs to Const using .toConst()
        try t1.copy(t2.toConst());
        try t2.copy(next.toConst());
    }

    std.debug.print("\nDone! Generated {} numbers.\n", .{n});
}
