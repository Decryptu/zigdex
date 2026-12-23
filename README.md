<div align="center">

# zigdex

<img width="128" height="128" alt="zigdex-logo" src="https://github.com/user-attachments/assets/203c4298-687c-4c72-b2ed-791f5768bab8" />

[![Zig](https://img.shields.io/badge/Zig-0.17.1-orange?logo=zig&logoColor=white)](https://ziglang.org/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A fast, lightweight Pokemon sprite viewer for your terminal written in Zig.

<img width="834" alt="zigdex-screenshot" src="https://github.com/user-attachments/assets/c2ebf09a-51d8-46d1-923f-0160882262ef" />

</div>

## Features

- Random Pokemon with 1/128 shiny chance
- Shiny variant support
- Sprites embedded in binary (works offline)
- Single self-contained executable
- Optimized for shell startup scripts

## Performance

Mean time of `random`, measured with `hyperfine -N` over at least 2000 runs:

| Command | macOS 27, Apple Silicon | Linux x86_64 |
|:---|---:|---:|
| `zigdex random` | 1.10 ms | 0.22 ms |
| `pokeget random` | 1.72 ms | 2.23 ms |
| `krabby random` | 4.07 ms | 6.84 ms |

```ascii
macOS
zigdex   ▓▓▓░░░░░░░  1.10ms  ← 3.7x faster than krabby
pokeget  ▓▓▓▓░░░░░░  1.72ms
krabby   ▓▓▓▓▓▓▓▓▓▓  4.07ms
```

<sub>For reference, `/usr/bin/true` takes 0.72 ms and an empty compiled C program about 1.0 ms on the same Mac. Linux runs used pokeget 1.6.7 and krabby 0.3.0, pinned to one core.</sub>

### Against its ports

zigdex has three ports that print the same bytes for every sprite: [goosedex](https://github.com/Decryptu/goosedex) in Goose, [rattledex](https://github.com/Decryptu/rattledex) in Rattle (Anthropic's verified language), and [blooddex](https://github.com/Decryptu/blooddex) in Blood.

On macOS 27, Apple Silicon (`hyperfine -N`, 3,000 runs of `random`):

| | zigdex | goosedex | blooddex |
|:---|---:|---:|---:|
| `random` | **1.17 ms** | 1.23 ms | 1.29 ms |
| `pikachu` | **1.15 ms** | 1.38 ms | 1.22 ms |
| `charizard-mega-x --shiny` | **1.11 ms** | 1.21 ms | 1.44 ms |
| `1 25 150` | **1.18 ms** | 1.31 ms | 1.23 ms |
| Peak memory | **1.56 MiB** | **1.56 MiB** | 1.61 MiB |
| Binary size | 1.23 MB | **1.21 MB** | 1.22 MB |

<sub>zigdex built with Zig 0.17.1 `-Doptimize=fast`, goosedex with its Makefile (`cc -O2`), blooddex with Blood 0.0.19 (`--opt s --lto full`).</sub>

Rattle only targets x86-64 Linux, so zigdex, rattledex and goosedex were measured together there:

| | zigdex | rattledex | goosedex |
|:---|---:|---:|---:|
| `random` | **0.19 ms** | 0.21 ms | 0.46 ms |
| `pikachu` | **0.17 ms** | 0.20 ms | 0.46 ms |
| `charizard-mega-x --shiny` | **0.19 ms** | 0.22 ms | 0.48 ms |
| `1 25 150` | **0.20 ms** | 0.24 ms | 0.48 ms |
| Peak memory | **0.38 MiB** | **0.38 MiB** | 1.05 MiB |
| Binary size | **1.20 MB** | 1.22 MB | 2.04 MB |

<sub>Hetzner CCX43 (AMD EPYC Milan), Ubuntu 26.04, Linux 7.0, mean of 5,000 runs with `hyperfine -N`. zigdex with Zig 0.17.1 `ReleaseFast`, goosedex with its Makefile (GCC 15.2, `-O2 -static`), rattledex with Rattle's O3 whole-program build. An empty static program takes about 0.16 ms to start and exit on this machine.</sub>

zigdex stays the fastest. rattledex is 30 to 40 µs behind, about half of it Rattle's runtime starting up, and in exchange its compiler proves it memory safe. goosedex pays for the Goose runtime's startup.

## Installation

### Homebrew (macOS)

```bash
brew tap Decryptu/tap
brew install zigdex
```

*Note: While zigdex is being reviewed for inclusion in Homebrew core, you can install it from my personal tap.*

### Manual Installation

Download the binary for your system from the [releases page](https://github.com/Decryptu/zigdex/releases) and add it to your PATH. There are builds for macOS and Linux, each on Apple Silicon or ARM64 (`aarch64`) and Intel or AMD (`x86_64`). The Linux ones are static, so they run on any distribution.

## Building

```bash
zig build
zig build test
```

This will:

1. Generate embedded sprites from your `assets/` directory at compile time
2. Create a single executable at `zig-out/bin/zigdex`
3. Embed all 1025 Pokemon sprites and 447 alternate forms directly into the binary

## Usage

```bash
# Random Pokemon among the 1025 species, not their alternate forms (1/128 chance for shiny)
zigdex random
zigdex --random

# Specific Pokemon by name
zigdex pikachu
zigdex bulbasaur charmander squirtle

# By Pokedex number
zigdex 25
zigdex 1 4 7

# Force shiny variant
zigdex pikachu --shiny
zigdex random --shiny

# Hide Pokemon name
zigdex pikachu --hide-name
zigdex random --hide-name
```

## Shell Integration

Add to your `.zshrc` or `.bashrc`:

```bash
# Show random Pokemon on terminal start, but not in scripts, scp or sftp
[[ $- == *i* ]] && zigdex --random --hide-name

# Or with fastfetch
alias fastfetch='zigdex --random --hide-name | command fastfetch --logo-type file-raw --logo -'
```

*Note: [fastfetch](https://github.com/fastfetch-cli/fastfetch) is a fast system information tool similar to neofetch.*

## Project Structure

```tree
zigdex/
├── src/
│   ├── main.zig       # Entry point and CLI
│   ├── args.zig       # Argument parser
│   └── sprites.zig    # Pokemon lookup and display
├── tools/
│   └── generate_sprites.zig  # Build-time sprite embedder
├── assets/
│   ├── pokemon.json
│   └── colorscripts/
│       ├── regular/   # Normal sprites
│       └── shiny/     # Shiny variants
└── build.zig
```

## Implementation Details

### Compile-Time Sprite Embedding

- The `generate_sprites.zig` tool runs during the build and replays each ANSI sprite into a pixel grid
- Every sprite is stored as a palette plus two pixels per cell, with 256-color sprites converted to truecolor and transparent borders cropped
- Each Pokemon's regular and shiny sprites share one deflate stream, and all streams are embedded as a single blob
- At runtime the sprite is inflated and drawn with half blocks, emitting only the color changes each cell needs and resetting colors at every line end
- The generator lists the sprites it read in a dep file, so `zig build` embeds them again when one changes
- No runtime filesystem dependencies
- Binary size: ~1.2MB (fully self-contained)

### Fast Random Selection

- Seeded from OS entropy
- 1/128 chance for shiny (mimicking main series games)
- O(1) lookup by index
- Zero filesystem I/O at runtime

### Pokemon Lookup

Supports multiple lookup methods:

- Case-insensitive name matching (`pikachu`, `FLABÉBÉ`, `"Charizard (Mega X)"`), with a straight or curly apostrophe (`"Farfetch'd"`)
- Slug matching (`charizard-mega-x`)
- Pokedex number (`25`, `150`)

Names and slugs are resolved with a binary search over a table sorted at build time. Unknown names and options are reported on stderr and make `zigdex` exit with status 1.

### Startup

- Uses Zig's minimal entry point: no environment map, allocator or thread pool is set up
- Writes straight to the file descriptor instead of going through `std.Io`, so on macOS dyld resolves only a handful of libSystem symbols at launch
- Lookup tables store offsets rather than pointers, leaving almost nothing for dyld to rebase
- No heap allocation at runtime
- A handful of system calls per run, with the sprite written in a single `write`

## Command-Line Options

| Option | Short | Description |
|--------|-------|-------------|
| `--random` | `-r` | Display random Pokemon (1/128 shiny) |
| `--shiny` | `-s` | Force shiny variant |
| `--hide-name` | | Don't print Pokemon name |
| `--help` | `-h` | Show help message |

## Requirements

- Zig 0.17.x
- Terminal with ANSI color support
- Pokemon sprite assets in `assets/` directory

## Recommended Terminals

For the best experience, we recommend using:

- [iTerm2](https://iterm2.com/) - Works great with zigdex
- [Ghostty](https://ghostty.org/) - Works great with zigdex

Both terminals provide excellent ANSI color support and render Pokemon sprites beautifully.

## License

MIT
