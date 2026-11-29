#!/usr/bin/env bash
# Build raylib for a page: vendor/libraylib.a, a WebAssembly library the game's
# wasm space links, as stage_raylib.sh builds the shared library the desktop
# game loads. neojac compiles it (`neojac cc -target wasm32-wasi`), so nothing
# else is installed; NEOJAC names the neojac to use when it is not on PATH.
#
# It is raylib as it is, with three things of the page's:
#   - its platform is web/raylib/rcore_web_host.c: the window is a canvas, and
#     the page tells the module what its user does;
#   - its graphics API is OpenGL ES 3.0, whose calls the module imports and the
#     page answers with the canvas's WebGL 2 context (site/host.js);
#   - its audio device is the page's (web/raylib/raudio_web_host.c).
# qpDepthFunc and qpReadDepth are added as stage_raylib.sh adds them.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENDOR="$REPO_ROOT/vendor"
NEOJAC="${NEOJAC:-neojac}"
RAYLIB_VERSION="6.0"
ARCHIVE_SHA256="2b3ee1e2120c7a0796b33062c7e9a694dd8a8caa56a96319ac8c8ecf54a90d0b"

# The Khronos headers rlgl includes for OpenGL ES 3.0, which no C library has.
KHRONOS="https://registry.khronos.org"
HEADERS=(
  "OpenGL/api/GLES3/gl3.h a0e4880142bd059bd4d7446f257920b5020b8bbb0a86eb0149cbd1ea2fcf8cb0"
  "OpenGL/api/GLES3/gl3platform.h a9e060dae5a2b11c5a889b679692b7089a10a7e03ebfbb6cf28217f6e322fb08"
  "OpenGL/api/GLES2/gl2.h ba5e8e1755642efeb2d0f34b4cfe261cdbf6471e7763a40c7de10dff4c3c4921"
  "OpenGL/api/GLES2/gl2ext.h 9afc725e9dda7c8b476e7337e75b22fa660ed462c169e203ec28c10e62f91f4c"
  "OpenGL/api/GLES2/gl2platform.h f5da0747540a50be5f44aad264aae45bdf157a192c40f17487dd9a2f99c71b6c"
  "EGL/api/KHR/khrplatform.h 7b1e01aaa7ad8f6fc34b5c7bdf79ebf5189bb09e2c4d2e79fc5d350623d11e83"
)

digest() {
  if command -v sha256sum >/dev/null; then
    sha256sum "$1" | cut -d ' ' -f 1
  else
    shasum -a 256 "$1" | cut -d ' ' -f 1
  fi
}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL "https://github.com/raysan5/raylib/archive/refs/tags/${RAYLIB_VERSION}.tar.gz" -o "$tmp/raylib.tar.gz"
if [[ "$(digest "$tmp/raylib.tar.gz")" != "$ARCHIVE_SHA256" ]]; then
  echo "Raylib source checksum mismatch" >&2; exit 1
fi
tar -xzf "$tmp/raylib.tar.gz" -C "$tmp"
src="$tmp/raylib-${RAYLIB_VERSION}/src"

for entry in "${HEADERS[@]}"; do
  path="${entry%% *}"
  want="${entry##* }"
  name="${path#*/api/}"
  mkdir -p "$tmp/gles/$(dirname "$name")"
  curl -fsSL "$KHRONOS/$path" -o "$tmp/gles/$name"
  if [[ "$(digest "$tmp/gles/$name")" != "$want" ]]; then
    echo "Khronos header checksum mismatch: $name" >&2; exit 1
  fi
done

cp "$REPO_ROOT/web/raylib/rcore_web_host.c" "$REPO_ROOT/web/raylib/raudio_web_host.c" "$src/platforms/"
python3 - "$src" <<'PATCH'
import sys

src = sys.argv[1]


def patch(name, before, after, what):
    path = src + "/" + name
    text = open(path).read()
    assert text.count(before) == 1, name + " no longer " + what + " where this expects"
    open(path, "w").write(text.replace(before, after))


patch(
    "rcore.c",
    '#elif defined(PLATFORM_MEMORY)\n    #include "platforms/rcore_memory.c"\n#else',
    '#elif defined(PLATFORM_MEMORY)\n    #include "platforms/rcore_memory.c"\n'
    '#elif defined(PLATFORM_WEB_HOST)\n    #include "platforms/rcore_web_host.c"\n#else',
    "chooses its platform",
)
# miniaudio for a page: its custom backend alone, which raudio_web_host.c is. It still
# compiles its thread type, which makes no thread here, and asks the C library for the
# priorities a thread is given: WASI's has none to give.
patch(
    "raudio.c",
    '#define MINIAUDIO_IMPLEMENTATION\n',
    '#if defined(PLATFORM_WEB_HOST)\n'
    '    #define MA_ENABLE_ONLY_SPECIFIC_BACKENDS\n'
    '    #define MA_ENABLE_CUSTOM\n'
    '    #include <pthread.h>\n'
    '    #include <sched.h>\n'
    '    static int sched_get_priority_min(int policy) { (void)policy; return 0; }\n'
    '    static int sched_get_priority_max(int policy) { (void)policy; return 0; }\n'
    '    static int pthread_attr_getschedparam(const pthread_attr_t *attr, struct sched_param *param) { (void)attr; (void)param; return -1; }\n'
    '    static int pthread_attr_setschedparam(pthread_attr_t *attr, const struct sched_param *param) { (void)attr; (void)param; return -1; }\n'
    '#endif\n'
    '#define MINIAUDIO_IMPLEMENTATION\n',
    "includes miniaudio",
)
patch(
    "raudio.c",
    '#undef PlaySound                        // Win32 API: windows.h > mmsystem.h defines PlaySound macro\n',
    '#undef PlaySound                        // Win32 API: windows.h > mmsystem.h defines PlaySound macro\n'
    '#if defined(PLATFORM_WEB_HOST)\n    #include "platforms/raudio_web_host.c"\n#endif\n',
    "includes miniaudio",
)
patch(
    "raudio.c",
    '    ma_result result = ma_context_init(NULL, 0, &ctxConfig, &AUDIO.System.context);\n',
    '#if defined(PLATFORM_WEB_HOST)\n'
    '    ma_backend backends[] = { ma_backend_custom };\n'
    '    ctxConfig.custom.onContextInit = WebHostContextInit;\n'
    '    ma_result result = ma_context_init(backends, 1, &ctxConfig, &AUDIO.System.context);\n'
    '#else\n'
    '    ma_result result = ma_context_init(NULL, 0, &ctxConfig, &AUDIO.System.context);\n'
    '#endif\n',
    "opens its audio context",
)
PATCH
cat >> "$src/rcore.c" <<'ADDITIONS'

// QuakePassion: GL state that rlgl does not expose.

// Set the depth comparison (GL_LEQUAL is rlgl's own; GL_EQUAL for depthFunc equal)
RLAPI void qpDepthFunc(int func)
{
    glDepthFunc((GLenum)func);
}

// Read the depth buffer (0 near, 1 far) at a point of the current viewport.
// WebGL gives no reading of the canvas's depth: every point reads as far.
RLAPI float qpReadDepth(float x, float y)
{
    return 1.0f;
}
ADDITIONS

flags=(
  -target wasm32-wasi -O2
  -DPLATFORM_WEB_HOST -DGRAPHICS_API_OPENGL_ES3
  -DSUPPORT_FILEFORMAT_JPG=1 -DSUPPORT_FILEFORMAT_TGA=1
  -D_WASI_EMULATED_SIGNAL -D_WASI_EMULATED_PROCESS_CLOCKS -D_WASI_EMULATED_MMAN -D_WASI_EMULATED_GETPID
  -I"$src" -I"$tmp/gles"
)
objects=()
for unit in rcore rshapes rtextures rtext rmodels raudio; do
  "$NEOJAC" cc "${flags[@]}" -c "$src/$unit.c" -o "$tmp/$unit.o"
  objects+=("$tmp/$unit.o")
done

mkdir -p "$VENDOR"
rm -f "$VENDOR/libraylib.a"
"$NEOJAC" ar rcs "$VENDOR/libraylib.a" "${objects[@]}"
echo "Staged raylib ${RAYLIB_VERSION} for a page in $VENDOR/libraylib.a"
