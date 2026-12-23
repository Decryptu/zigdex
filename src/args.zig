const std = @import("std");

const Flag = enum { help, random, shiny, hide_name };

const flags: std.StaticStringMap(Flag) = .initComptime(.{
    .{ "-h", .help },
    .{ "--help", .help },
    .{ "-r", .random },
    .{ "--random", .random },
    .{ "random", .random },
    .{ "-s", .shiny },
    .{ "--shiny", .shiny },
    .{ "--hide-name", .hide_name },
});

pub const Args = struct {
    help: bool = false,
    random: bool = false,
    shiny: bool = false,
    hide_name: bool = false,
    name_count: usize = 0,
    /// The first argument that looks like an option but isn't one.
    unknown: ?[]const u8 = null,
};

/// Every argument that is not a flag names a Pokemon; no name starts with a dash.
pub fn isName(arg: []const u8) bool {
    return flags.get(arg) == null and !isOption(arg);
}

fn isOption(arg: []const u8) bool {
    return arg.len > 0 and arg[0] == '-';
}

pub fn parse(args: []const [*:0]const u8) Args {
    var result: Args = .{};
    for (args) |ptr| {
        const arg = std.mem.span(ptr);
        const flag = flags.get(arg) orelse {
            if (!isOption(arg)) {
                result.name_count += 1;
            } else if (result.unknown == null) {
                result.unknown = arg;
            }
            continue;
        };
        switch (flag) {
            .help => result.help = true,
            .random => result.random = true,
            .shiny => result.shiny = true,
            .hide_name => result.hide_name = true,
        }
    }
    return result;
}

pub const usage =
    \\zigdex - Display Pokemon sprites in your terminal
    \\
    \\Usage: zigdex [options] [pokemon...]
    \\
    \\Options:
    \\  -r, --random, random    Display a random pokemon (1/128 chance for shiny)
    \\  -s, --shiny             Show shiny variant
    \\  --hide-name             Don't print the Pokemon's name
    \\  -h, --help              Show this help
    \\
    \\Examples:
    \\  zigdex pikachu
    \\  zigdex pikachu --shiny --hide-name
    \\  zigdex bulbasaur charmander squirtle
    \\  zigdex random
    \\  zigdex --random
    \\  zigdex 1 25 150
    \\
;
