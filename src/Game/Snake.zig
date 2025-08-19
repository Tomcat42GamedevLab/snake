const std = @import("std");
const mem = std.mem;
const heap = std.heap;
const ArrayListUnmanaged = std.ArrayListUnmanaged;

const Game = @import("Game");
const Point = Game.Point;
const w4 = @import("w4");

pub const Direction = struct {
    pub const Up = Point.init(0, -1);
    pub const Down = Point.init(0, 1);
    pub const Left = Point.init(-1, 0);
    pub const Right = Point.init(1, 0);
};

body: ArrayListUnmanaged(Point) = .empty,
direction: Point = .{},

pub fn init(allocator: mem.Allocator) !@This() {
    const direction = Point.init(1, 0);

    var body = try ArrayListUnmanaged(Point).initCapacity(allocator, 3);
    body.appendSliceAssumeCapacity(&.{
        Point.init(2, 0),
        Point.init(1, 0),
        Point.init(0, 0),
    });

    return @This(){
        .body = body,
        .direction = direction,
    };
}

pub fn deinit(this: *@This()) void {
    this.body.deinit();
}

pub fn draw(this: *const @This()) void {
    // Body
    w4.DRAW_COLORS.* = 0x0043;
    for (this.body.items) |p|
        w4.rect(
            p.x * Game.PIXEL_SIZE,
            p.y * Game.PIXEL_SIZE,
            Game.PIXEL_SIZE,
            Game.PIXEL_SIZE,
        );

    // Head
    w4.DRAW_COLORS.* = 0x0004;
    w4.rect(
        this.body.items[0].x * Game.PIXEL_SIZE,
        this.body.items[0].y * Game.PIXEL_SIZE,
        Game.PIXEL_SIZE,
        Game.PIXEL_SIZE,
    );
}

pub fn update(this: *@This()) void {
    const body = this.body.items;
    const len = body.len;

    var i: usize = len - 1;
    while (i > 0) : (i -= 1) body[i] = body[i - 1];

    body[0] = Point{
        .x = @mod(body[0].x + this.direction.x, w4.SCREEN_SIZE / Game.PIXEL_SIZE),
        .y = @mod(body[0].y + this.direction.y, w4.SCREEN_SIZE / Game.PIXEL_SIZE),
    };
}

pub fn move(this: *@This(), new_dir: Point) void {
    // Ignore the oposite direction
    if (this.direction.x + new_dir.x == 0 and this.direction.y + new_dir.y == 0)
        return;

    if (new_dir.eql(Direction.Up) or new_dir.eql(Direction.Down) or
        new_dir.eql(Direction.Left) or new_dir.eql(Direction.Right))
        this.direction = new_dir;
}

pub fn head(this: *const @This()) Point {
    return this.body.items[0];
}

pub fn tail(this: *const @This()) Point {
    return this.body.items[this.body.items.len - 1];
}

pub fn bodyWithoutHead(this: *const @This()) []const Point {
    return this.body.items[1..this.body.items.len];
}

pub fn grow(this: *@This(), allocator: mem.Allocator) void {
    this.body.append(allocator, this.tail()) catch
        @panic("failed to grow snake");
}

pub fn isDead(this: *const @This()) bool {
    for (this.bodyWithoutHead()) |body| if (body.eql(this.head())) return true;
    return false;
}
