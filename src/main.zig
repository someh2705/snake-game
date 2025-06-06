const raylib = @import("raylib");
const std = @import("std");
const game = @import("game.zig");

pub fn main() anyerror!void {
    const screen_width = 640;
    const screen_height = 480;
    const max_speed = 240;
    var current_speed: i32 = 120;

    var game_instance = try game.Game.init(std.heap.page_allocator, screen_width, screen_height);
    defer game_instance.deinit();

    raylib.initWindow(screen_width, screen_height, "snake game");
    defer raylib.closeWindow();
    raylib.setTargetFPS(current_speed);

    while (!raylib.windowShouldClose()) {
        if (raylib.isKeyDown(.q)) break;

        if (raylib.isKeyDown(.a)) {
            game_instance.direction.x = -1;
            game_instance.direction.y = 0;
        }

        if (raylib.isKeyDown(.s)) {
            game_instance.direction.x = 0;
            game_instance.direction.y = 1;
        }

        if (raylib.isKeyDown(.w)) {
            game_instance.direction.x = 0;
            game_instance.direction.y = -1;
        }

        if (raylib.isKeyDown(.d)) {
            game_instance.direction.x = 1;
            game_instance.direction.y = 0;
        }

        raylib.beginDrawing();
        defer raylib.endDrawing();
        raylib.clearBackground(raylib.Color.white);

        if (try game_instance.move()) {
            if (current_speed < max_speed) {
                current_speed += 10;
            }
            raylib.setTargetFPS(current_speed);
        }

        raylib.drawRectangle(@intCast(game_instance.food.x), @intCast(game_instance.food.y), @intCast(game_instance.food_size), @intCast(game_instance.food_size), raylib.Color.red);

        for (game_instance.snake.items) |item| {
            raylib.drawRectangle(@intCast(item.x), @intCast(item.y), game_instance.size, game_instance.size, raylib.Color.green);
        }
    }
}
