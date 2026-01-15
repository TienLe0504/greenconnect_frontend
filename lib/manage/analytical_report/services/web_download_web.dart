/// Web implementation for file download
/// This file is used when dart:html is available (Web platform)

import 'package:universal_html/html.dart' as html;
import 'dart:convert';

Future<void> saveAndLaunchFile(List<int> bytes, String fileName) async {
  final anchor =
      html.AnchorElement(
          href:
              'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,${base64.encode(bytes)}',
        )
        ..setAttribute('download', fileName)
        ..click();

  anchor.remove(); // Clean up
}
