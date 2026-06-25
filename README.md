# file_selector_ohos

[![pub package](https://img.shields.io/pub/v/file_selector_ohos.svg)](https://pub.dev/packages/file_selector_ohos)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

HarmonyOS NEXT implementation of Flutter's [file_selector](https://pub.dev/packages/file_selector) plugin.

## Features

- ✅ Open single/multiple files
- ✅ Open directory picker
- ✅ Save file dialog
- ✅ File type filtering (by extension)
- ✅ Automatic file caching for URI resolution
- ✅ User cancellation handling

## Requirements

- HarmonyOS NEXT (API 12+)
- Flutter for HarmonyOS (3.24.0+)
- DevEco Studio 5.0+

## Installation

```yaml
dependencies:
  file_selector_ohos:
    git:
      url: https://github.com/ramonouyang/file_selector_ohos.git
      ref: main
```

Or for local development:

```yaml
dependencies:
  file_selector_ohos:
    path: ../file_selector_ohos
```

## Usage

The plugin implements `FileSelectorPlatform`, so it works transparently with the `file_selector` API:

```dart
import 'package:file_selector/file_selector.dart';

// Open single file
final file = await openFile(
  acceptedTypeGroups: [
    XTypeGroup(
      label: 'PDFs',
      extensions: ['pdf'],
    ),
  ],
);

// Open multiple files
final files = await openFiles(
  acceptedTypeGroups: [
    XTypeGroup(
      label: 'Images',
      extensions: ['jpg', 'png', 'gif'],
    ),
  ],
);

// Open directory
final dirPath = await getDirectoryPath();

// Save file
final savePath = await saveFile(
  suggestedName: 'document.pdf',
);
```

## Platform-Specific Notes

### File Caching

HarmonyOS uses content URIs for file access. This plugin automatically copies selected files to the app's cache directory and returns local file paths for compatibility with other plugins.

### MIME Types

The plugin infers MIME types from file extensions. Common formats are supported out of the box.

## Architecture

```
file_selector_ohos/
├── lib/
│   └── file_selector_ohos.dart          # Dart implementation
├── ohos/
│   └── src/main/ets/
│       └── components/plugin/
│           └── FileSelectorOhosPlugin.ets  # ArkTS native layer
└── example/
    └── lib/main.dart                      # Example app
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [Flutter file_selector](https://pub.dev/packages/file_selector) - Original plugin
- [HarmonyOS File Picker API](https://developer.huawei.com/consumer/en/doc/harmonyos-references-V13/js-apis-file-picker-V13) - Native API reference
