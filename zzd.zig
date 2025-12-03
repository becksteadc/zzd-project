const std = @import("std");


pub fn main() !void {
	var debug_allocator: std.heap.DebugAllocator(.{}) = .init;
	defer _ = debug_allocator.deinit();
	const allocator = debug_allocator.allocator();
	const args = try std.process.argsAlloc(allocator); 
	defer std.process.argsFree(allocator, args);

	if (args.len != 2) {
		std.debug.print("Usage: zzd <filename>\n", .{});
		return;
	}

	var read_buffer: [64]u8 = undefined;
	const cwd = std.fs.cwd();
	const file_handle = try cwd.openFile(args[1], .{.mode=.read_only,});
	defer file_handle.close();

	var write_buffer: [64]u8 = undefined;
	var stdout_writer = std.fs.File.stdout().writer(&write_buffer);
	//var file_reader = file_handle.reader(&read_buffer);

        var bytes_read: usize = 1; //seems like a hack... must run while loop at least once
        var offset_counter: u64 = 0;
        outer: while (bytes_read > 0) {
            bytes_read = try file_handle.read(&read_buffer);
            var i: u8 = 0;
            while (i < bytes_read) : (i += if (bytes_read - i > 16) 16 else @intCast(bytes_read - i)) {
                const print_len = if (64 - i < 16) 64 - i else 16;
                const print_slice = read_buffer[i..i + print_len];
                stdout_writer.interface.print("{x:0>8}\t", .{offset_counter}) catch {
                    std.debug.print("Failed to write offset counter to stdout", .{});
                    break :outer;
                };
                stdout_writer.interface.print("{x} {x} {x} {x} {x} {x} {x} {x}\n", .{
                    print_slice[0..2],
                    print_slice[2..4],
                    print_slice[4..6],
                    print_slice[6..8],
                    print_slice[8..10],
                    print_slice[10..12],
                    print_slice[12..14],
                    print_slice[14..16],
                }) catch {
                        std.debug.print("Failed to write to stdout", .{});
                        break :outer;
                };

                offset_counter += 0x10;
            }
	}
	try stdout_writer.interface.flush();
	
	//std.debug.print("Arguments passed to program: {s}\n count: {d}", .{args[0], args.len});

}
