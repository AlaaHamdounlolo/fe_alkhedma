import 'package:fe_alkhedma/features/media/application/media_image_service.dart';
import 'package:fe_alkhedma/features/media/domain/media_models.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('compression policy preserves the caller-provided settings', () {
    const policy = MediaCompressionPolicy(
      minWidth: 1280,
      minHeight: 1280,
      quality: 80,
      format: CompressFormat.jpeg,
    );

    expect(policy.quality, 80);
    expect(policy.format, CompressFormat.jpeg);
    expect(MediaContentType.values, contains(MediaContentType.jpeg));
  });
}
