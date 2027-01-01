# Install Aigui

This repository publishes install material and release binaries. Application source is not included here.

## Quick install (Linux x86_64)

When a Linux release asset is available:

```bash
curl -fsSL https://raw.githubusercontent.com/keepdevops/aigui/main/install.sh | bash
```

The script downloads the latest matching asset from [keepdevops/aigui Releases](https://github.com/keepdevops/aigui/releases), verifies the archive, and installs the `aigui` binary into `~/.local/bin` (or a directory you set with `AIGUI_INSTALL_DIR`).

Make sure `~/.local/bin` is on your `PATH`, then run:

```bash
aigui
```

## Manual download

1. Open [Releases](https://github.com/keepdevops/aigui/releases).
2. Download the asset for your platform (for example `aigui-*-linux-x86_64.tar.gz`).
3. Extract and place `aigui` on your `PATH`, or run it from the extract directory.

Asset naming used by `install.sh`:

| Platform | Asset pattern |
|----------|---------------|
| Linux x86_64 | `aigui-*-linux-x86_64.tar.gz` |

Only platforms that have a published asset are supported for binary install. macOS and Windows packages appear here when published; until then, use Releases if an asset exists for your OS, or build from private source if you have access.

## System requirements

Requirements match the upstream build setup.

### Linux (for example Ubuntu)

Runtime / build packages typically include:

```bash
sudo apt-get install -y \
  cmake build-essential pkg-config \
  libgl1-mesa-dev libx11-dev libxrandr-dev libxinerama-dev \
  libxcursor-dev libxi-dev libxext-dev
```

For running a prebuilt binary, OpenGL (Mesa) and X11 libraries are the important runtime pieces.

### macOS

- Xcode Command Line Tools (or full Xcode) when building.
- Builds target Apple Silicon (`arm64`). llama.cpp is configured with Metal and Accelerate on Apple platforms.
- OpenGL is used for the ImGui UI backends.

### Windows

- A C++ toolchain with OpenGL support (Visual Studio or MinGW) when building.
- GLFW and other dependencies are normally built from project submodules in the private source tree.
- OpenGL-capable drivers are required to run the app.

## After install

1. Start `aigui`.
2. **LLM → Load Model…** and pick any `.gguf` on disk (native file picker; no fixed models directory).
3. Use **LLM Chat**, the **Node Editor** (**Build → Run Graph**), and **UML Canvas** as needed.

## Product site

[https://keepdevops.github.io/aigui/](https://keepdevops.github.io/aigui/)
