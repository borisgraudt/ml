#include "camera/camera.h"

#include <cstdlib>
#include <iostream>
#include <string>

namespace {

void PrintUsage(const char* argv0) {
  std::cerr << "Usage: " << argv0 << " [device_index]\n"
            << "  device_index  Capture device (default: 0)\n\n"
            << "Quit preview with 'q' or Esc.\n"
            << "If capture fails, grant Camera access to your terminal, or try "
               "another index.\n";
}

}  // namespace

int main(int argc, char** argv) {
  if (argc > 1) {
    const std::string arg = argv[1];
    if (arg == "-h" || arg == "--help") {
      PrintUsage(argv[0]);
      return 0;
    }
  }

  const int device = argc > 1 ? std::atoi(argv[1]) : 0;

  ml::Camera camera(device);
  if (!camera.Run()) {
    std::cerr << "Hint: bazel run //app:ml -- 1\n";
    return 1;
  }
  return 0;
}
