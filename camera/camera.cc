#include "camera/camera.h"

#include <iostream>

#include <opencv2/highgui.hpp>
#include <opencv2/videoio.hpp>

namespace ml {
namespace {

constexpr int kFrameWidth = 1280;
constexpr int kFrameHeight = 720;
constexpr int kKeyQ = 'q';
constexpr int kKeyEsc = 27;

}  // namespace

Camera::Camera(int device_index) : device_index_(device_index) {}

bool Camera::Run(const std::string& window_name) {
  cv::VideoCapture cap(device_index_);
  if (!cap.isOpened()) {
    std::cerr << "Failed to open camera index " << device_index_ << '\n';
    return false;
  }

  cap.set(cv::CAP_PROP_FRAME_WIDTH, kFrameWidth);
  cap.set(cv::CAP_PROP_FRAME_HEIGHT, kFrameHeight);

  std::cout << "Camera running — press 'q' or Esc to quit.\n";

  cv::Mat frame;
  while (cap.read(frame) && !frame.empty()) {
    cv::imshow(window_name, frame);
    const int key = cv::waitKey(1) & 0xFF;
    if (key == kKeyQ || key == kKeyEsc) {
      break;
    }
  }

  cv::destroyWindow(window_name);
  return true;
}

}  // namespace ml
