import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'file_selector_ohos Example',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const FileSelectorDemo(),
    );
  }
}

class FileSelectorDemo extends StatefulWidget {
  const FileSelectorDemo({super.key});

  @override
  State<FileSelectorDemo> createState() => _FileSelectorDemoState();
}

class _FileSelectorDemoState extends State<FileSelectorDemo> {
  String _result = 'No file selected';
  final List<String> _selectedFiles = [];

  Future<void> _openSingleFile() async {
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: 'Documents',
          extensions: ['pdf', 'doc', 'docx', 'txt'],
        ),
        XTypeGroup(
          label: 'Images',
          extensions: ['jpg', 'jpeg', 'png', 'gif'],
        ),
        XTypeGroup(
          label: 'All Files',
        ),
      ],
    );

    setState(() {
      if (file != null) {
        _result = 'Selected: ${file.name}\nPath: ${file.path}';
        _selectedFiles.clear();
        _selectedFiles.add(file.path);
      } else {
        _result = 'Cancelled';
      }
    });
  }

  Future<void> _openMultipleFiles() async {
    final files = await openFiles(
      acceptedTypeGroups: [
        XTypeGroup(
          label: 'Images',
          extensions: ['jpg', 'jpeg', 'png', 'gif', 'webp'],
        ),
      ],
    );

    setState(() {
      if (files.isNotEmpty) {
        _result = 'Selected ${files.length} files:';
        _selectedFiles.clear();
        for (final file in files) {
          _selectedFiles.add('${file.name}: ${file.path}');
        }
      } else {
        _result = 'Cancelled';
      }
    });
  }

  Future<void> _openDirectory() async {
    final dirPath = await getDirectoryPath();

    setState(() {
      if (dirPath != null) {
        _result = 'Directory: $dirPath';
        _selectedFiles.clear();
      } else {
        _result = 'Cancelled';
      }
    });
  }

  Future<void> _saveFile() async {
    final savePath = await saveFile(
      suggestedName: 'document.pdf',
    );

    setState(() {
      if (savePath != null) {
        _result = 'Save path: $savePath';
        _selectedFiles.clear();
      } else {
        _result = 'Cancelled';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('file_selector_ohos Example'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Buttons
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _openSingleFile,
                  icon: const Icon(Icons.file_open),
                  label: const Text('Open File'),
                ),
                ElevatedButton.icon(
                  onPressed: _openMultipleFiles,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Open Files'),
                ),
                ElevatedButton.icon(
                  onPressed: _openDirectory,
                  icon: const Icon(Icons.folder),
                  label: const Text('Open Directory'),
                ),
                ElevatedButton.icon(
                  onPressed: _saveFile,
                  icon: const Icon(Icons.save),
                  label: const Text('Save File'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Result display
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Result:',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(_result),
                  ],
                ),
              ),
            ),

            // File list
            if (_selectedFiles.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Selected Files:',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _selectedFiles.length,
                  itemBuilder: (context, index) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.insert_drive_file),
                        title: Text(
                          _selectedFiles[index],
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
