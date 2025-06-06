const std = @import("std");
const raylib = @import("raylib");
const point = @import("point.zig");

pub const Game = struct {
    const Self = @This();

    direction: point.Point = point.Point{},
    allocator: std.mem.Allocator,
    width: i16,
    height: i16,
    snake: std.ArrayList(point.Point),
    size: i32 = 1,
    food_size: i32 = 5,
    food: point.Point = point.Point{},

    pub fn init(allocator: std.mem.Allocator, width: i16, height: i16) !*Self {
        const game = try allocator.create(Game);
        game.* = .{
            .width = width,
            .height = height,
            .snake = std.ArrayList(point.Point).init(allocator),
            .allocator = allocator,
        };

        game.food.x = 25;
        game.food.y = 15;

        try game.snake.append(point.Point{ .x = 20, .y = 15 });

        return game;
    }

    pub fn move(self: *Self) !bool {
        var i = self.snake.items.len - 1;
        const tail_x = self.snake.items[i].x;
        const tail_y = self.snake.items[i].y;

        while (i > 0) : (i -= 1) {
            self.snake.items[i].x = self.snake.items[i - 1].x;
            self.snake.items[i].y = self.snake.items[i - 1].y;
        }

        const head = &self.snake.items[0];

        head.x += self.direction.x;
        head.y += self.direction.y;

        if (head.x == -1) {
            head.x = self.width - 1;
        }

        if (head.x == self.width) {
            head.x = 0;
        }

        if (head.y == -1) {
            head.y = self.height - 1;
        }

        if (head.y == self.height) {
            head.y = 0;
        }

        if (self.collision(&self.food)) {
            try self.snake.append(point.Point{ .x = tail_x, .y = tail_y });
            self.fresh_food();
            self.size = @divFloor(@as(i32, @intCast(self.snake.items.len)), 10) + 10;
            return true;
        }

        return false;
    }

    pub fn fresh_food(self: *Self) void {
        const seed: u64 = @intCast(std.time.nanoTimestamp());
        var prng = std.Random.DefaultPrng.init(seed);
        var rng = prng.random();

        self.food.x = rng.intRangeAtMost(i16, 0, self.width - 1);
        self.food.y = rng.intRangeAtMost(i16, 0, self.height - 1);
    }

    pub fn deinit(self: *Self) void {
        self.snake.deinit();
    }

    fn collision(self: *Self, food: *point.Point) bool {
        const head = self.snake.items[0];

        const distance = @divFloor(self.size + self.food_size, @as(i16, 2));

        const dist_x = @abs(head.x - food.x);
        const dist_y = @abs(head.y - food.y);

        return (dist_x <= distance and dist_y <= distance);
    }
};
