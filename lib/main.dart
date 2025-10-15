import 'package:flutter/material.dart';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart'; // Uncomment if using external storage

Future<Map<String, List<File>>> findDuplicateFiles() async {
  final duplicates = <String, List<File>>{};

  // Optional: Request permission if using external storage
  // final status = await Permission.storage.request();
  // if (!status.isGranted) return duplicates;

  final dir = await getApplicationDocumentsDirectory(); // Cross-platform

  final files = await dir.list(recursive: true).toList();
  final fileList = files.whereType<File>();

  for (var file in fileList) {
    try {
      final bytes = await file.readAsBytes();
      final hash = md5.convert(bytes).toString();
      duplicates.putIfAbsent(hash, () => []).add(file);
    } catch (e) {
      debugPrint('Error reading ${file.path}: $e');
    }
  }

  duplicates.removeWhere((key, value) => value.length < 2);
  return duplicates;
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Duplicate File Finder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Duplicate File Finder'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Map<String, List<File>> _duplicates = {};
  bool _isLoading = false;
  final Set<String> _selectedPaths = {};

  Future<void> _scanDuplicates() async {
    setState(() => _isLoading = true);
    final results = await findDuplicateFiles();
    setState(() {
      _duplicates = results;
      _isLoading = false;
    });
  }

  Future<void> _deleteSelectedFiles() async {
    for (var path in _selectedPaths) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        debugPrint('Failed to delete $path: $e');
      }
    }

    setState(() {
      _selectedPaths.clear();
    });

    await _scanDuplicates();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Selected files deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _duplicates.isEmpty
              ? Center(
                  child: ElevatedButton(
                    onPressed: _scanDuplicates,
                    child: const Text('Scan for Duplicates'),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        children: _duplicates.entries.map((entry) {
                          return ExpansionTile(
                            title: Text(
                                'Duplicate group (${entry.value.length} files)'),
                            children: entry.value.map((file) {
                              return CheckboxListTile(
                                title: Text(file.path),
                                value: _selectedPaths.contains(file.path),
                                onChanged: (bool? selected) {
                                  setState(() {
                                    if (selected == true) {
                                      _selectedPaths.add(file.path);
                                    } else {
                                      _selectedPaths.remove(file.path);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          );
                        }).toList(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ElevatedButton.icon(
                        onPressed: _selectedPaths.isEmpty
                            ? null
                            : _deleteSelectedFiles,
                        icon: const Icon(Icons.delete),
                        label: const Text('Delete Selected Files'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
