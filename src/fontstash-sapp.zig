//------------------------------------------------------------------------------
//  clear.zig
//
//  Just clear the framebuffer with an animated color.
//------------------------------------------------------------------------------
const sokol = @import("sokol");
const slog = sokol.log;
const sg = sokol.gfx;
const sgl = sokol.gl;
const sapp = sokol.app;
const sglue = sokol.glue;
const print = @import("std").debug.print;
const std = @import("std");
const assert = std.debug.assert;
const sc = @cImport({
    @cInclude("fontstash.h");
    @cInclude("sokol/sokol_gfx.h");
    @cInclude("sokol_fontstash.h");
});

const state = struct {
    var dpi_scale: f32 = 1;
    var pass_action: sg.PassAction = .{};
    var fons: *sc.FONScontext = undefined;
    var width: i32 = 800;
    var height: i32 = 600;
    var font_normal: c_int = sc.FONS_INVALID;
    var font_italic: c_int = sc.FONS_INVALID;
    var font_bold: c_int = sc.FONS_INVALID;
    var font_japanese: c_int = sc.FONS_INVALID;
    var font_normal_data: [:0]const u8 = @embedFile("DroidSerif-Regular.ttf");
    var font_italic_data: [:0]const u8 = @embedFile("DroidSerif-Italic.ttf");
    var font_bold_data: [:0]const u8 = @embedFile("DroidSerif-Bold.ttf");
    var font_japanese_data: [:0]const u8 = @embedFile("DroidSansJapanese.ttf");
};

export fn init() void {
    state.dpi_scale = sapp.dpiScale();

    sg.setup(.{
        .environment = sglue.environment(),
        .logger = .{ .func = slog.func },
    });

    sgl.setup(.{
        .logger = .{ .func = slog.func },
    });

    state.pass_action.colors[0] = .{
        .load_action = .CLEAR,
        .clear_value = .{ .r = 1, .g = 1, .b = 0, .a = 1 },
    };

    print("Backend: {}\n", .{sg.queryBackend()});

    const atlas_dim: c_int = @intCast(round_pow2(512 * state.dpi_scale));
    state.fons = sc.sfons_create(&.{
        .width = atlas_dim,
        .height = atlas_dim,
    }).?;

    state.font_normal = sc.fonsAddFontMem(state.fons, "sans", @ptrCast(@constCast(state.font_normal_data)), @intCast(state.font_normal_data.len), 0);
    state.font_italic = sc.fonsAddFontMem(state.fons, "sans-italic", @ptrCast(@constCast(state.font_italic_data)), @intCast(state.font_italic_data.len), 0);
    state.font_bold = sc.fonsAddFontMem(state.fons, "sans-bold", @ptrCast(@constCast(state.font_bold_data)), @intCast(state.font_bold_data.len), 0);
    state.font_japanese = sc.fonsAddFontMem(state.fons, "sans-japanese", @ptrCast(@constCast(state.font_japanese_data)), @intCast(state.font_japanese_data.len), 0);
    assert(state.font_normal != sc.FONS_INVALID);
    assert(state.font_italic != sc.FONS_INVALID);
    assert(state.font_bold != sc.FONS_INVALID);
    assert(state.font_japanese != sc.FONS_INVALID);
}

export fn frame() void {
    const dpis = state.dpi_scale;

    const white = sc.sfons_rgba(255, 255, 255, 255);
    const black = sc.sfons_rgba(0, 0, 0, 255);
    const brown = sc.sfons_rgba(192, 128, 0, 128);
    const blue = sc.sfons_rgba(0, 192, 255, 255);
    sc.fonsClearState(state.fons);

    sgl.defaults();
    sgl.matrixModeProjection();
    sgl.ortho(0, sapp.widthf(), sapp.heightf(), 0, -1, 1);

    const sx: f32 = 50 * dpis;
    const sy: f32 = 50 * dpis;
    var dx: f32 = sx;
    var dy: f32 = sy;
    var lh: f32 = 0;

    const fs = state.fons;
    assert(state.font_normal != sc.FONS_INVALID);
    assert(state.font_italic != sc.FONS_INVALID);
    assert(state.font_bold != sc.FONS_INVALID);
    assert(state.font_japanese != sc.FONS_INVALID);

    // the quick brown fox jumps over the lazy dog
    sc.fonsSetFont(fs, state.font_normal);
    sc.fonsSetSize(fs, 124 * dpis);
    sc.fonsVertMetrics(fs, null, null, &lh);
    dx = sx;
    dy += lh;
    sc.fonsSetColor(fs, white);
    dx = sc.fonsDrawText(fs, dx, dy, "The quick ", null);

    sc.fonsSetFont(fs, state.font_italic);
    sc.fonsSetSize(fs, 48 * dpis);
    sc.fonsSetColor(fs, brown);
    dx = sc.fonsDrawText(fs, dx, dy, "brown ", null);

    sc.fonsSetFont(fs, state.font_normal);
    sc.fonsSetSize(fs, 24 * dpis);
    sc.fonsSetColor(fs, white);
    dx = sc.fonsDrawText(fs, dx, dy, "fox ", null);

    sc.fonsVertMetrics(fs, null, null, &lh);
    dx = sx;
    dy += lh * 1.2;
    sc.fonsSetFont(fs, state.font_italic);
    dx = sc.fonsDrawText(fs, dx, dy, "jumps over ", null);
    sc.fonsSetFont(fs, state.font_bold);
    dx = sc.fonsDrawText(fs, dx, dy, "the lazy ", null);
    sc.fonsSetFont(fs, state.font_normal);
    dx = sc.fonsDrawText(fs, dx, dy, "dog.", null);

    // now is the time...
    dx = sx;
    dy += lh * 1.2;
    sc.fonsSetSize(fs, 12.0 * dpis);
    sc.fonsSetFont(fs, state.font_normal);
    sc.fonsSetColor(fs, blue);
    _ = sc.fonsDrawText(fs, dx, dy, "Now is the time for all good men to come to the aid of the party.", null);

    // irish
    sc.fonsVertMetrics(fs, null, null, &lh);
    dx = sx;
    dy += lh * 1.2 * 2;
    sc.fonsSetSize(fs, 18.0 * dpis);
    sc.fonsSetFont(fs, state.font_italic);
    sc.fonsSetColor(fs, white);
    _ = sc.fonsDrawText(fs, dx, dy, "Ég get etið gler án þess að meiða mig.", null);

    // japanese
    sc.fonsVertMetrics(fs, null, null, &lh);
    dx = sx;
    dy += lh * 1.2;
    sc.fonsSetFont(fs, state.font_japanese);
    _ = sc.fonsDrawText(fs, dx, dy, "私はガラスを食べられます。それは私を傷つけません。", null);

    // font alignment
    sc.fonsSetSize(fs, 18.0 * dpis);
    sc.fonsSetFont(fs, state.font_normal);
    sc.fonsSetColor(fs, white);
    dx = 50 * dpis;
    dy = 350 * dpis;
    line(dx - 10 * dpis, dy, dx + 250 * dpis, dy);
    sc.fonsSetAlign(fs, sc.FONS_ALIGN_LEFT | sc.FONS_ALIGN_TOP);
    dx = sc.fonsDrawText(fs, dx, dy, "Top", null);
    dx += 10 * dpis;
    sc.fonsSetAlign(fs, sc.FONS_ALIGN_LEFT | sc.FONS_ALIGN_MIDDLE);
    dx = sc.fonsDrawText(fs, dx, dy, "Middle", null);
    dx += 10 * dpis;
    sc.fonsSetAlign(fs, sc.FONS_ALIGN_LEFT | sc.FONS_ALIGN_BASELINE);
    dx = sc.fonsDrawText(fs, dx, dy, "Baseline", null);
    dx += 10 * dpis;
    sc.fonsSetAlign(fs, sc.FONS_ALIGN_LEFT | sc.FONS_ALIGN_BOTTOM);
    _ = sc.fonsDrawText(fs, dx, dy, "Bottom", null);
    dx = 150 * dpis;
    dy = 400 * dpis;
    line(dx, dy - 30 * dpis, dx, dy + 80.0 * dpis);
    sc.fonsSetAlign(fs, sc.FONS_ALIGN_LEFT | sc.FONS_ALIGN_BASELINE);
    _ = sc.fonsDrawText(fs, dx, dy, "Left", null);
    dy += 30 * dpis;
    sc.fonsSetAlign(fs, sc.FONS_ALIGN_CENTER | sc.FONS_ALIGN_BASELINE);
    _ = sc.fonsDrawText(fs, dx, dy, "Center", null);
    dy += 30 * dpis;
    sc.fonsSetAlign(fs, sc.FONS_ALIGN_RIGHT | sc.FONS_ALIGN_BASELINE);
    _ = sc.fonsDrawText(fs, dx, dy, "Right", null);

    // blur
    dx = 500 * dpis;
    dy = 350 * dpis;
    sc.fonsSetAlign(fs, sc.FONS_ALIGN_LEFT | sc.FONS_ALIGN_BASELINE);
    sc.fonsSetSize(fs, 60.0 * dpis);
    sc.fonsSetFont(fs, state.font_italic);
    sc.fonsSetColor(fs, white);
    sc.fonsSetSpacing(fs, 5.0 * dpis);
    sc.fonsSetBlur(fs, 10.0);
    _ = sc.fonsDrawText(fs, dx, dy, "Blurry...", null);

    // drop shadow
    dy += 50.0 * dpis;
    sc.fonsSetSize(fs, 18.0 * dpis);
    sc.fonsSetFont(fs, state.font_bold);
    sc.fonsSetColor(fs, black);
    sc.fonsSetSpacing(fs, 0.0);
    sc.fonsSetBlur(fs, 3.0);
    _ = sc.fonsDrawText(fs, dx, dy + 2, "DROP THAT SHADOW", null);
    sc.fonsSetColor(fs, white);
    sc.fonsSetBlur(fs, 0);
    _ = sc.fonsDrawText(fs, dx, dy, "DROP THAT SHADOW", null);

    // flush font commands
    sc.sfons_flush(fs);

    var pass_action: sg.PassAction = .{};
    pass_action.colors[0].load_action = sg.LoadAction.CLEAR;
    pass_action.colors[0].clear_value = .{ .r = 0.3, .g = 0.3, .b = 0.3, .a = 1 };
    sg.beginPass(.{
        .action = pass_action,
        .swapchain = sglue.swapchain(),
    });
    sgl.draw();
    sg.endPass();
    sg.commit();

    // const g = state.pass_action.colors[0].clear_value.g + 0.01;
    // state.pass_action.colors[0].clear_value.g = if (g > 1.0) 0.0 else g;
    // sg.beginPass(.{ .action = state.pass_action, .swapchain = sglue.swapchain() });
    // sg.endPass();
    // sg.commit();
}

export fn cleanup() void {
    sc.sfons_destroy(state.fons);
    sgl.shutdown();
    sg.shutdown();
}

pub fn main() void {
    sapp.run(.{
        .init_cb = init,
        .frame_cb = frame,
        .cleanup_cb = cleanup,
        .width = state.width,
        .height = state.height,
        .icon = .{ .sokol_default = true },
        .window_title = "clear.zig",
        .logger = .{ .func = slog.func },
        .win32_console_attach = true,
    });
}

fn round_pow2(v: f32) u32 {
    var vi: u32 = @intFromFloat(v);
    vi -= 1;
    for (0..5) |i| {
        const j: u3 = @intCast(i);
        const vj: u5 = @as(u5, 1) << j;
        vi |= vi >> vj;
    }
    return vi + 1;
}

fn line(sx: f32, sy: f32, ex: f32, ey: f32) void {
    sgl.beginLines();
    sgl.c4b(255, 255, 0, 128);
    sgl.v2f(sx, sy);
    sgl.v2f(ex, ey);
    sgl.end();
}

test round_pow2 {
    const t = std.testing;

    try t.expectEqual(32, round_pow2(24));
    try t.expectEqual(512, round_pow2(300));
    try t.expectEqual(1024, round_pow2(600));
}
