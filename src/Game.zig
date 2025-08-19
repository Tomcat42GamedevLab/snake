const std = @import("std");
const time = std.time;
const mem = std.mem;
const Allocator = mem.Allocator;
const heap = std.heap;
const FixedBufferAllocator = heap.FixedBufferAllocator;

pub const palettes = @import("palettes");
pub const sprites = @import("sprites");
const w4 = @import("w4");

pub const Fruit = @import("Game/Fruit.zig");
pub const Point = @import("Game/Point.zig");
pub const Snake = @import("Game/Snake.zig");
pub const Score = @import("Game/Score.zig");

const State = enum {
    NotStarted,
    Running,
    Paused,
    Win,
    Over,
};

pub const PIXEL_SIZE = 8;

allocator: mem.Allocator = undefined,
random: std.Random = undefined,
snake: Snake = .{},
fruit: Fruit = .{},
score: Score = .{ .goal = 20 },
frame: usize = 0,
gamepad: u8 = 0,
state: State = .NotStarted,

pub fn init(allocator: mem.Allocator, random: std.Random) !@This() {
    const snake = try Snake.init(allocator);
    var fruit = Fruit.init(.{ .x = 0, .y = 0 });
    fruit.randomize(random);

    w4.PALETTE.* = palettes.bittersweet;

    return .{
        .allocator = allocator,
        .random = random,
        .snake = snake,
        .fruit = fruit,
    };
}

pub fn deinit(this: *@This()) void {
    this.snake.deinit();
}

pub fn update(this: *@This()) !void {
    loop: switch (this.state) {
        .NotStarted => continue :loop .Running,
        .Running => {
            this.frame += 1;

            this.input();

            if (this.frame % 15 == 0) {
                this.snake.update();
                this.colide();
            }

            this.fruit.draw();
            this.snake.draw();
            try this.score.draw(this.allocator);
        },
        .Paused => w4.trace("Paused"),
        .Win => w4.trace("You Win!"),
        .Over => w4.trace("Game Over"),
    }
}

fn input(this: *@This()) void {
    const gamepad = w4.GAMEPAD1.*;
    const pressed = gamepad & (gamepad ^ this.gamepad);

    if (pressed & w4.BUTTON_LEFT != 0)
        this.snake.move(Snake.Direction.Left);

    if (pressed & w4.BUTTON_RIGHT != 0)
        this.snake.move(Snake.Direction.Right);

    if (pressed & w4.BUTTON_UP != 0)
        this.snake.move(Snake.Direction.Up);

    if (pressed & w4.BUTTON_DOWN != 0)
        this.snake.move(Snake.Direction.Down);

    if (pressed & w4.BUTTON_1 != 0)
        this.state = switch (this.state) {
            .Paused => .Running,
            else => .Paused,
        };

    this.gamepad = gamepad;
}

fn colide(this: *@This()) void {
    if (this.snake.isDead()) {
        this.state = .Over;
        return;
    }

    const snake_head = this.snake.head();
    if (snake_head.eql(this.fruit.position)) {
        this.score.add(1);
        this.snake.grow(this.allocator);
        this.fruit.randomize(this.random);
    }
}
