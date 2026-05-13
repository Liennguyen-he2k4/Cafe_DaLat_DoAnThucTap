import 'package:image_picker/image_picker.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();

  /// Chọn ảnh từ thư viện. Trả về bytes (Uint8List) để hỗ trợ cả Web & Mobile.
  Future<(String name, List<int> bytes)?> pickFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    return (picked.name, bytes.toList());
  }

  /// Chụp ảnh từ camera. Trả về bytes (Uint8List) để hỗ trợ cả Web & Mobile.
  Future<(String name, List<int> bytes)?> takePhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    return (picked.name, bytes.toList());
  }
}