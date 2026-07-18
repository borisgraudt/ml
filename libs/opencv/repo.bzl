"""Locate a system OpenCV install and expose it as a Bazel `cc_library`.

Discovery order:
  1. `$OPENCV_PREFIX`
  2. `pkg-config` (`opencv5` → `opencv4` → `opencv`)
  3. Homebrew (`opencv` → `opencv@5` → `opencv@4`)
"""

_MODULES = (
    "core",
    "imgproc",
    "imgcodecs",
    "videoio",
    "highgui",
    "flann",
    "geometry",
)

_BUILD_TEMPLATE = """\
load("@rules_cc//cc:cc_library.bzl", "cc_library")

package(default_visibility = ["//visibility:public"])

cc_library(
    name = "opencv",
    srcs = [
{srcs}
    ],
    hdrs = glob(["include/**"]),
    includes = ["include"],
    linkopts = [
        "-Wl,-rpath,{lib_dir}",
    ],
)
"""

def _run(rctx, args):
    result = rctx.execute(args)
    if result.return_code != 0:
        return None
    out = result.stdout.strip()
    return out or None

def _find_prefix(rctx):
    if "OPENCV_PREFIX" in rctx.os.environ:
        return rctx.os.environ["OPENCV_PREFIX"]

    for pkg in ("opencv5", "opencv4", "opencv"):
        prefix = _run(rctx, ["pkg-config", "--variable=prefix", pkg])
        if prefix:
            return prefix

    for formula in ("opencv", "opencv@5", "opencv@4"):
        prefix = _run(rctx, ["brew", "--prefix", formula])
        if prefix:
            return prefix

    fail(
        "OpenCV not found. Install it (`brew install opencv`) " +
        "or set OPENCV_PREFIX to the install root.",
    )

def _detect_include_dir(rctx, prefix):
    for candidate in (
        prefix + "/include/opencv5",
        prefix + "/include/opencv4",
        prefix + "/include",
    ):
        if rctx.path(candidate).exists:
            return candidate
    fail("OpenCV headers not found under %s/include" % prefix)

def _opencv_impl(rctx):
    prefix = _find_prefix(rctx)
    include_dir = _detect_include_dir(rctx, prefix)
    lib_dir = prefix + "/lib"

    if not rctx.path(lib_dir).exists:
        fail("OpenCV lib dir missing: %s" % lib_dir)

    rctx.symlink(include_dir, "include")
    rctx.symlink(lib_dir, "lib")

    src_lines = []
    for mod in _MODULES:
        dylib = "lib/libopencv_%s.dylib" % mod
        if rctx.path(dylib).exists:
            src_lines.append('        "%s",' % dylib)

    if not src_lines:
        fail("No libopencv_*.dylib found in %s" % lib_dir)

    rctx.file(
        "BUILD.bazel",
        _BUILD_TEMPLATE.format(
            srcs = "\n".join(src_lines),
            lib_dir = lib_dir,
        ),
    )
    rctx.file("WORKSPACE", "")

opencv_repository = repository_rule(
    implementation = _opencv_impl,
    local = True,
    environ = ["OPENCV_PREFIX", "PKG_CONFIG_PATH", "PATH"],
    doc = "Configures a system OpenCV install (Homebrew / pkg-config).",
)
