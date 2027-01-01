#!/usr/bin/env bash
# Install the latest Aigui release binary from keepdevops/aigui Releases.
set -euo pipefail

REPO="${AIGUI_REPO:-keepdevops/aigui}"
INSTALL_DIR="${AIGUI_INSTALL_DIR:-${HOME}/.local/bin}"
API_BASE="${AIGUI_API_BASE:-https://api.github.com}"
TMP_DIR=""

cleanup() {
  if [[ -n "${TMP_DIR}" && -d "${TMP_DIR}" ]]; then
    rm -rf "${TMP_DIR}"
  fi
}
trap cleanup EXIT

die() {
  echo "install.sh: $*" >&2
  exit 1
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "missing required command: $1"
}

detect_platform() {
  local os arch
  os="$(uname -s | tr '[:upper:]' '[:lower:]')"
  arch="$(uname -m)"

  case "${os}" in
    linux) os="linux" ;;
    darwin) os="darwin" ;;
    mingw*|msys*|cygwin*) os="windows" ;;
    *) die "unsupported OS: $(uname -s). See https://github.com/${REPO}/releases" ;;
  esac

  case "${arch}" in
    x86_64|amd64) arch="x86_64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) die "unsupported architecture: ${arch}. See https://github.com/${REPO}/releases" ;;
  esac

  PLATFORM="${os}-${arch}"
}

asset_suffix_for_platform() {
  case "$1" in
    linux-x86_64) echo "linux-x86_64.tar.gz" ;;
    *)
      die "no install mapping for platform '$1'. Download manually from https://github.com/${REPO}/releases"
      ;;
  esac
}

fetch_latest_release_json() {
  local url="${API_BASE}/repos/${REPO}/releases/latest"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL \
      -H "Accept: application/vnd.github+json" \
      -H "X-GitHub-Api-Version: 2022-11-28" \
      "${url}"
  else
    wget -qO- \
      --header="Accept: application/vnd.github+json" \
      --header="X-GitHub-Api-Version: 2022-11-28" \
      "${url}"
  fi
}

download_file() {
  local url="$1"
  local out="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fL --retry 3 --retry-delay 2 -o "${out}" "${url}"
  else
    wget -O "${out}" "${url}"
  fi
}

pick_asset() {
  local release_json_file="$1"
  local suffix="$2"
  local tag="$3"
  SUFFIX="${suffix}" TAG="${tag}" RELEASE_JSON_FILE="${release_json_file}" python3 - <<'PY'
import json, os
suffix = os.environ["SUFFIX"]
tag = os.environ["TAG"]
with open(os.environ["RELEASE_JSON_FILE"], encoding="utf-8") as fh:
    data = json.load(fh)
assets = data.get("assets") or []
tag_bare = tag[1:] if tag.startswith("v") else tag
preferred = [
    f"aigui-{tag_bare}-{suffix}",
    f"aigui-{tag}-{suffix}",
]
exact = None
fuzzy = None
for a in assets:
    name = a.get("name") or ""
    url = a.get("browser_download_url") or ""
    if not name or not url:
        continue
    if name in preferred:
        exact = (name, url)
        break
    if name.startswith("aigui") and (name.endswith("-" + suffix) or name.endswith(suffix)):
        fuzzy = (name, url)
chosen = exact or fuzzy
if chosen:
    print(f"{chosen[0]}\t{chosen[1]}")
PY
}

main() {
  need_cmd uname
  need_cmd tar
  need_cmd mktemp
  need_cmd find
  need_cmd install
  if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
    die "need curl or wget"
  fi
  need_cmd python3

  detect_platform
  local suffix
  suffix="$(asset_suffix_for_platform "${PLATFORM}")"

  TMP_DIR="$(mktemp -d)"

  echo "Looking up latest release for ${REPO} (${PLATFORM})..."
  local release_json_file="${TMP_DIR}/release.json"
  fetch_latest_release_json > "${release_json_file}" || die "failed to fetch latest release metadata"

  local tag asset_name asset_url parsed
  tag="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1], encoding="utf-8")).get("tag_name") or "")' "${release_json_file}")"
  [[ -n "${tag}" ]] || die "latest release has no tag_name"

  parsed="$(pick_asset "${release_json_file}" "${suffix}" "${tag}" || true)"
  asset_name="${parsed%%$'\t'*}"
  asset_url="${parsed#*$'\t'}"
  [[ -n "${asset_name}" && -n "${asset_url}" && "${asset_name}" != "${asset_url}" ]] || \
    die "no release asset matching '*${suffix}' in ${tag}. See https://github.com/${REPO}/releases"

  echo "Downloading ${asset_name} (${tag})..."
  local archive="${TMP_DIR}/${asset_name}"
  download_file "${asset_url}" "${archive}" || die "download failed: ${asset_url}"

  echo "Extracting..."
  tar -xzf "${archive}" -C "${TMP_DIR}"

  local binary
  binary="$(find "${TMP_DIR}" -type f -name aigui | head -n 1 || true)"
  [[ -n "${binary}" ]] || die "archive did not contain an 'aigui' binary"

  mkdir -p "${INSTALL_DIR}"
  install -m 755 "${binary}" "${INSTALL_DIR}/aigui"

  echo "Installed: ${INSTALL_DIR}/aigui"
  if ! command -v aigui >/dev/null 2>&1; then
    echo "Add ${INSTALL_DIR} to your PATH, for example:"
    echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
  fi
  echo "Run: aigui"
}

main "$@"
