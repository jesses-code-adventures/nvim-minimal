# nvim-minimal

My attempt at making a more minimal nvim config, without sacrificing the little joys in life.

Note this config is only compatible with Neovim 0.12.0+ (nightly only, until `vim.pack` is fully released).

## Image previews

Install `chafa` (`brew install chafa`) to preview images in fzf-lua's preview pane.
PNG, JPEG, GIF, WebP, AVIF, BMP, ICO, TIFF, and SVG files render as colored terminal
symbols, including in Rex and tmux. Animated images show a still frame. Regular
files keep the existing text preview.
Opening an image from Oil (or with `:edit`) also renders it in a terminal buffer,
which prevents accidentally writing over the image. Reopen the file to rerender
after changing the window size.

## Font previews

Install `harfbuzz` and `chafa` (`brew install harfbuzz chafa`) to render font
specimens in fzf-lua and when opening fonts from Oil or with `:edit`.
TTF, OTF, TTC, and OTC extensions show sample text, letters, numbers,
and punctuation without installing the font. Collections show the first face.
The specimen uses terminal symbols, so fine details are approximate.
Press `-` to return to Oil with the font selected. Reopen to fit a resized window.

## Audio playback

Opening an audio file from Oil, fzf-lua, or `:edit` plays it in a playback buffer
using `ffplay` (`brew install ffmpeg`). Highlighting files in fzf-lua is silent.
WAV, MP3, Ogg, Opus, FLAC, M4A, AAC, AIFF, and WMA extensions are supported.
Press `<Space>` to play/stop, `r` to restart, or `s` to stop. Leaving the buffer
stops playback; `-` returns to Oil with the audio file selected.

## C / C++

Requires `clangd` on your PATH (included with Apple's command-line developer tools).
Tree-sitter installs the C and C++ parsers automatically.

- Completion, diagnostics, navigation, and code actions use clangd and the existing LSP mappings (`gd`, `grr`, `gra`, `K`).
- `<leader>F` formats through clangd; it uses the project's `.clang-format`, or LLVM style if none exists. A separate `clang-format` executable is not needed.
- For project-specific include paths and compiler flags, generate `compile_commands.json`. For CMake projects: `cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON` (with a Makefiles or Ninja generator). clangd also searches `build/` automatically. Other build directories need `CompileFlags: { CompilationDatabase: path/to/build }` in a project `.clangd` file.

## C#

Requires the .NET 9 SDK and `dotnet tool install --global csharp-ls --version 0.20.0`.
This version works with .NET 9; newer server versions require newer SDKs.
Neovim launches it from `~/.dotnet/tools/csharp-ls`, so that directory need not be on PATH.
Tree-sitter installs the C# parser automatically.

Open a `.cs` file inside a project with a `.csproj`, `.sln`, or `.slnx` file.
Completion, diagnostics, navigation, and code actions use the existing LSP
mappings (`gd`, `grr`, `gra`, `K`); `<leader>F` formats through the server.
