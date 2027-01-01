# Aigui

**Node-based desktop LLM IDE** in C++: chat, visual graphs, code generation, and UML in one local app.

Built with CMake, llama.cpp (GGUF), Dear ImGui (+ imgui-node-editor), and Metal on macOS.

**Product site:** [https://keepdevops.github.io/aigui/](https://keepdevops.github.io/aigui/)

This repository holds the public website and installation material. Prebuilt binaries are published under [Releases](https://github.com/keepdevops/aigui/releases).

Owner: Bret Kuhne, Coficube LLC. [Apache-2.0](LICENSE)

## Install

Quick install (Linux x86_64 when a matching release asset is published):

```bash
curl -fsSL https://raw.githubusercontent.com/keepdevops/aigui/main/install.sh | bash
```

Or download a package from [Releases](https://github.com/keepdevops/aigui/releases). Full steps: [INSTALL.md](INSTALL.md).

After install, run `aigui`, then **LLM → Load Model…** and choose any `.gguf` file.

## System requirements

- **All platforms:** OpenGL-capable GPU/drivers; a local `.gguf` model for chat and graph inference.
- **Linux:** Mesa / OpenGL and X11 libraries (for example `libgl1`, `libx11` on Debian/Ubuntu).
- **macOS:** Apple Silicon (arm64) builds use Metal and Accelerate for llama.cpp; Xcode Command Line Tools if you rebuild locally.
- **Windows:** OpenGL-capable drivers; Visual Studio or MinGW if you rebuild locally.

See [INSTALL.md](INSTALL.md) for package lists and install options per platform.

## License

[Apache License 2.0](LICENSE), Copyright 2026 Bret Kuhne, Coficube LLC.

Third-party libraries bundled in the application retain their own licenses.
