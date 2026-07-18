#pragma once

#include <string>

namespace ml {

// Opens a capture device and runs a blocking preview loop.
class Camera {
 public:
  explicit Camera(int device_index = 0);

  // Shows frames until the user presses 'q' or Esc.
  // Returns false if the device could not be opened.
  [[nodiscard]] bool Run(const std::string& window_name = "camera");

 private:
  int device_index_;
};

}  // namespace ml
