import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class CanvasKitImagePatch {
  // Tránh lỗi giải mã bằng phương pháp tối ưu hóa BoxFit
  static BoxFit get fit => kIsWeb ? BoxFit.contain : BoxFit.cover;
}