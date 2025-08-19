x: i32 = 0,
y: i32 = 0,

pub fn init(x: i32, y: i32) @This() {
    return @This(){ .x = x, .y = y };
}

pub fn eql(this: @This(), other: @This()) bool {
    return this.x == other.x and this.y == other.y;
}
