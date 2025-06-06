const raylib = @import("raylib");
const std = @import("std");
const game = @import("game.zig");

pub fn main() anyerror!void {
    const screen_width = 1280;
    const screen_height = 960;
    const cell_size = 20;
    const max_speed = 32;
    var speed: u16 = 128;

    var game_instance = try game.Game.init(std.heap.page_allocator, 64, 48);
    defer game_instance.deinit();

    raylib.initWindow(screen_width, screen_height, "snake game");
    defer raylib.closeWindow();
    raylib.setTargetFPS(120);

    var previous_time = std.time.milliTimestamp();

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

        const now = std.time.milliTimestamp();
        if (now - previous_time >= speed) {
            previous_time = now;
            if (try game_instance.move()) {
                if (speed > max_speed) {
                    speed -= 4;
                }
            }
        }

        raylib.beginDrawing();
        defer raylib.endDrawing();
        raylib.clearBackground(raylib.Color.white);

        raylib.drawCircle(@intCast(game_instance.food.x * cell_size + cell_size / 2), @intCast(game_instance.food.y * cell_size + cell_size / 2), @floatFromInt(cell_size / 2), raylib.Color.red);

        for (game_instance.snake.items) |item| {
            raylib.drawRectangle(@intCast(item.x * cell_size), @intCast(item.y * cell_size), @intCast(cell_size), @intCast(cell_size), raylib.Color.green);
        }
    }
}
