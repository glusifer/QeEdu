import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  try {
    await integrationDriver(
      onScreenshot:
          (
            String screenshotName,
            List<int> screenshotBytes, [
            Map<String, Object?>? args,
          ]) async {
            final File image = File('Screenshots/$screenshotName.png');
            if (!image.parent.existsSync()) {
              image.parent.createSync(recursive: true);
            }
            image.writeAsBytesSync(screenshotBytes);
            print('Saved screenshot: Screenshots/$screenshotName.png');
            return true;
          },
    );
  } catch (e) {
    print('Error occurred: $e');
  }
}
