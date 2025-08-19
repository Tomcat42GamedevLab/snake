const std = @import("std");
const Random = std.Random;

const Game = @import("Game");
const sprites = Game.sprites;
const Point = Game.Point;
const w4 = @import("w4");

position: Point = .{},

pub fn init(position: Point) @This() {
    return .{ .position = position };
}

pub fn draw(this: *const @This()) void {
    w4.DRAW_COLORS.* = 0x4320;
    // w4.rect(this.position.x * Game.PIXEL_SIZE, this.position.y * Game.PIXEL_SIZE, Game.PIXEL_SIZE, Game.PIXEL_SIZE);
    const fruit = sprites.fruit;
    w4.blit(
        &fruit.data,
        this.position.x * Game.PIXEL_SIZE,
        this.position.y * Game.PIXEL_SIZE,
        fruit.width,
        fruit.height,
        fruit.flags,
    );
}

pub fn randomize(this: *@This(), rng: Random) void {
    this.position.x = rng.intRangeAtMost(i32, 0, w4.SCREEN_SIZE / Game.PIXEL_SIZE);
    this.position.y = rng.intRangeAtMost(i32, 0, w4.SCREEN_SIZE / Game.PIXEL_SIZE);
}
