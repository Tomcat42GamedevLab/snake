const std = @import("std");
const mem = std.mem;
const fmt = std.fmt;

const Game = @import("Game");
const w4 = @import("w4");

total: usize = 0,
goal: usize = 20,

pub fn init(total: usize, goal: usize) @This() {
    return @This(){
        .total = total,
        .goal = goal,
    };
}

pub fn add(this: *@This(), points: usize) void {
    this.total += points;
}

pub fn win(this: *const @This()) bool {
    return this.total >= this.goal;
}

pub fn reset(this: *@This()) void {
    this.total = 0;
}

pub fn draw(this: *const @This(), allocator: mem.Allocator) !void {
    const score = try fmt.allocPrint(allocator, "Score: {d}/{d}", .{ this.total, this.goal });
    defer allocator.free(score);
    w4.text(score, 0, 0);
}
