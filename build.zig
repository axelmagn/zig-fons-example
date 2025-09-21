const std = @import("std");
const Build = std.Build;

var target: Build.ResolvedTarget = undefined;
var optimize: std.builtin.OptimizeMode = undefined;

pub fn build(b: *Build) !void {
    target = b.standardTargetOptions(.{});
    optimize = b.standardOptimizeOption(.{});
    try build_fons_zig(b);
}

/// zig Fontstash Example
fn build_fons_zig(b: *Build) !void {
    try patch_sokol_with_fontstash(b);

    const dep_sokol = b.dependency("sokol", .{
        .target = target,
        .optimize = optimize,
    });

    const lib_sokol_clib = dep_sokol.artifact("sokol_clib");

    const fons_mod = b.addModule("fons-zig", .{
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{
                .name = "sokol",
                .module = dep_sokol.module("sokol"),
            },
        },
        .root_source_file = b.path("src/fontstash-sapp.zig"),
    });
    fons_mod.addIncludePath(b.path("src/c_patch/"));
    fons_mod.linkLibrary(lib_sokol_clib);

    const cfontstash_bin = b.addExecutable(.{
        .name = "fons-zig",
        .root_module = fons_mod,
    });
    b.installArtifact(cfontstash_bin);

    const fons_test = b.addTest(.{
        .root_module = fons_mod,
    });

    const run_fons_test = b.addRunArtifact(fons_test);
    b.installArtifact(fons_test);

    const test_step = b.step("test", "run test");
    test_step.dependOn(&run_fons_test.step);
}

/// just grab the cflags of the first file we find
fn extract_sokol_cflags(b: *Build) ![]const []const u8 {
    const dep_sokol = b.dependency("sokol", .{
        .target = target,
        .optimize = optimize,
    });
    const mod_sokol = dep_sokol.module("mod_sokol_clib");
    for (mod_sokol.link_objects.items) |lobj| {
        if (lobj == .c_source_file) {
            return lobj.c_source_file.flags;
        }
    }
    return error.no_csrc_found;
}

fn patch_sokol_with_fontstash(b: *Build) !void {
    const dep_sokol = b.dependency("sokol", .{
        .target = target,
        .optimize = optimize,
    });
    const mod_sokol = dep_sokol.module("mod_sokol_clib");

    mod_sokol.addIncludePath(b.path("src/c_patch/"));

    const cflags = try extract_sokol_cflags(b);
    mod_sokol.addIncludePath(dep_sokol.path("src/sokol/c"));
    mod_sokol.addCSourceFile(.{
        .file = b.path("src/c_patch/fontstash.c"),
        .flags = cflags,
        .language = .c,
    });
    mod_sokol.link_libc = true;
}

fn inspect_sokol(b: *Build) !void {
    const dep_sokol = b.dependency("sokol", .{
        .target = target,
        .optimize = optimize,
    });

    const mod_sokol = dep_sokol.module("mod_sokol_clib");

    std.debug.print("LINK OBJECTS\n", .{});
    for (mod_sokol.link_objects.items) |lobj| {
        if (lobj != .c_source_file) continue;
        const csrc = lobj.c_source_file;
        std.debug.print("{any}\n", .{csrc.file});
        for (csrc.flags) |cflag| {
            std.debug.print("\t{s}\n", .{cflag});
        }
    }
}
