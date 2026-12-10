# mach-zed

[Zed](https://zed.dev) extension for the [Mach](https://github.com/briar-systems/mach) programming language.

## Features

- **Syntax highlighting** for Mach 7 via [mach-tree-sitter](https://github.com/briar-systems/mach-tree-sitter)
- **Outline** of functions, records, unions, tags and their cases, type aliases, module-level `val` and `var`, tests, and `fwd` re-exports
- **Auto-indentation** for blocks, records, unions, tags, initializer lists, parameter and argument lists, decorators, and `asm` bodies
- **Bracket matching** for `{}`, `[]`, `()` and `#[ ]`, and auto-closing for `{}`, `[]`, `()`, `""`, `''`
- **Comment toggling** with `#`
- **mirl** (`.mirl`), the text form of [mirl](https://github.com/briar-systems/mirl)'s IR that mach's `--emit ir` writes: highlighting of its keywords, types, opcodes, attributes, literals, labels and values, an outline of its functions, their blocks, structures and globals, indentation and bracket matching, via the mirl grammar in mach-tree-sitter
- **masc** (`.masc`), [masc](https://github.com/briar-systems/masc)'s assembly source that mach's `--emit asm` writes, for x86, AArch64, RISC-V, SPIR-V and WebAssembly: highlighting of its mnemonics, directives, labels, registers, operand words, relocation specifiers, literals and comments, an outline of the symbols it defines, indentation and bracket matching, via the masc grammar in mach-tree-sitter
- **LSP integration** with `mach lsp`, the language server in the [Mach compiler](https://github.com/briar-systems/mach) you have installed

## Installation

### From the Zed Extension Registry

Search for **Mach** in Zed's extension panel (`zed: extensions`) and click **Install**.

### Development

Clone this repository:

```bash
git clone https://github.com/briar-systems/mach-zed.git
```

In Zed, run `zed: install dev extension` from the command palette and select the `mach-zed` directory. Zed builds the grammar and the WASM component and loads the extension. A dev extension replaces the registry copy while it is installed. Building it needs Rust installed through `rustup`.

## Language Server

The language server is the Mach compiler itself. The extension starts it as `mach lsp`, so the server reads your source and `mach.toml` exactly as `mach build` does, and it is never a version behind the compiler you build with. It needs mach 7.10 or later.

When you open a `.mach` file, Zed resolves the compiler in this order:

1. The binary path in your Zed settings (see [Configuration](#configuration) below).
2. `mach` on your `$PATH`.

Nothing is downloaded. With no `mach` found, Zed shows that in the language server status. Install a [mach release](https://github.com/briar-systems/mach/releases), or point the settings at a compiler you built.

Versions of this extension before 0.12 started `mls`, a separate server from [mach-lsp](https://github.com/briar-systems/mach-lsp), and downloaded it for you. Those downloads are removed from the extension's work directory the first time this version loads.

### Building the WASM Extension

If you're developing the extension locally and need to rebuild the WASM component:

```bash
cd mach-zed
cargo build --release --target wasm32-wasip2
```

> **Note:** You need the `wasm32-wasip2` target installed:
> ```bash
> rustup target add wasm32-wasip2
> ```

The compiled `.wasm` file will be at `target/wasm32-wasip2/release/mach_zed.wasm`. Zed handles building and loading the WASM automatically when installing from the extension registry or through `zed: install dev extension`.

## Configuration

### Editor Settings

You can customize Mach-specific editor settings in your Zed `settings.json`:

```json
{
    "languages": {
        "Mach": {
            "tab_size": 4,
            "hard_tabs": false,
            "format_on_save": "off"
        }
    }
}
```

### Language Server Binary

To use a specific compiler, set its path in your Zed `settings.json`:

```json
{
    "lsp": {
        "mach-lsp": {
            "binary": {
                "path": "/absolute/path/to/mach"
            }
        }
    }
}
```

The extension passes the argument `lsp`. Leave `binary.arguments` unset: when you set it, your arguments replace that one.

The settings key was `lsp.mls` before 0.12. Settings under the old key are no longer read, so move them to `lsp.mach-lsp`.

### Language Server Options

The server reads its options once, when it starts. Set them under `lsp.mach-lsp.initialization_options`. Zed passes them to the server unchanged and restarts it when they change:

```json
{
    "lsp": {
        "mach-lsp": {
            "initialization_options": {
                "trace": "messages",
                "traceFile": "/home/me/mach-lsp.log"
            }
        }
    }
}
```

| key | value | environment fallback |
| --- | --- | --- |
| `trace` | `"off"`, `"messages"` (what each message is, no contents) or `"bodies"` (also message contents, which include your source code) | `MACH_LSP_TRACE` |
| `traceFile` | the file the trace is appended to, a relative path being under the workspace root. Without it or `MACH_LSP_TRACE_FILE`, the trace goes to the server's stderr, which Zed shows in its language server log | `MACH_LSP_TRACE_FILE` |
| `requestDeadlineMs` | how long a request may wait on analysis before the server gives up on it, at least `1000` | `MACH_LSP_REQUEST_DEADLINE_MS` |

An option takes precedence over its environment variable, which takes precedence over the server's default. Nothing is traced unless `trace` or `MACH_LSP_TRACE` turns it on. An unknown key or an unusable value is ignored, noted in the trace, and never stops the server from starting.

Leave `requestDeadlineMs` unset unless you have a reason to change it. Past the deadline the server cancels the waiting requests and restarts its analysis worker. Loading a project does not count against it.

The server does not read `lsp.mach-lsp.settings`, so options placed there have no effect.

### Compiler Compatibility

A project states the compilers it builds with as `[project].mach` in its `mach.toml`. The server is the compiler on your `$PATH`, so a project it refuses to load is one `mach build` refuses too, for the same reason. It reports why as an error on `mach.toml` and as a notification, and the error clears once you save the fix or install a compiler the project accepts.

## Project Structure

```
mach-zed/
├── .github/workflows/ci.yml    # CI (fmt, clippy, wasm build, query checks)
├── extension.toml              # Extension manifest (grammars, LSP, metadata)
├── Cargo.toml                  # Rust WASM extension build configuration
├── src/
│   └── lib.rs                  # WASM extension entry point (language_server_command)
├── languages/
│   └── mach/
│       ├── config.toml         # Language configuration (brackets, comments, etc.)
│       ├── brackets.scm        # Bracket matching queries
│       ├── highlights.scm      # Syntax highlighting queries
│       ├── indents.scm         # Auto-indentation queries
│       ├── outline.scm         # Document outline queries
│       └── overrides.scm       # String and comment scopes for auto-closing
├── CHANGELOG.md
└── README.md
```

## How It Works

Zed extensions with language server support require a Rust WASM component that implements the `Extension` trait from `zed_extension_api`. The key method is `language_server_command`, which returns the command Zed should execute to start the LSP.

The extension resolves the compiler in this order and starts it with the argument `lsp`:

1. **User settings**: `lsp.mach-lsp.binary.path` in Zed's `settings.json`
2. **System PATH**: `worktree.which("mach")` searches `$PATH`

If neither succeeds, Zed shows the reason in the language server status.

## Contributing

1. Clone this repo alongside [mach-tree-sitter](https://github.com/briar-systems/mach-tree-sitter).
2. Edit queries in `languages/mach/` and reload the Zed extension to test.
3. For grammar changes, update `mach-tree-sitter` and bump the `rev` in `[grammars.mach]` of `extension.toml`.
4. For LSP integration changes, edit `src/lib.rs` and rebuild the WASM component.

Highlight queries are coupled to the grammar. A query may only name node types, fields and tokens the pinned `mach-tree-sitter` revision produces, and one that names anything else makes Zed drop the whole file, taking all highlighting with it. So a query for new syntax lands together with the grammar bump that introduces it, never ahead of one. CI compiles every query against the pinned grammar, and locally each must pass `tree-sitter query --grammar-path <mach-tree-sitter checkout> <file>.scm <sample>.mach`.

The grammar's own `queries/highlights.scm` is the reference for how its nodes are meant to be captured. This extension carries its own copy because Zed uses its own capture names (`@keyword`, `@type`, `@variant`, `@variable.special`, `@embedded` and so on). A few grammar facts shape the queries:

- Primitive types are `type_identifier` nodes like any other type, told apart by spelling (`u1`, the integer widths through `u512`/`i512`, `f16`/`f32`/`f64`, `ptr`, and vectors such as `f32x4`).
- A comptime name (`$mach`, `$size_of`) is a `comptime_identifier`. As the function of a call it is an intrinsic, otherwise a comptime read, so no list of intrinsics is kept here.
- An `asm` block is an `asm_head` (masc's selection) and one raw `asm_body`, so `{name}` operands inside it are not separate nodes.
- A comment is one `comment` node, with no doc comment kind.
- Later patterns take precedence over earlier ones on the same node.

## License

[MIT](./LICENSE)
