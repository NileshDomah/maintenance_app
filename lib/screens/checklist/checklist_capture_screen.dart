import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import 'checklist_preview_screen.dart';

/// Lets a technician build a multi-page checklist scan: capture pages with
/// the camera (or pick existing images), crop/rotate each one, reorder
/// them, then hand the ordered page list off to the preview/save step
/// which merges them into one PDF. An already-existing PDF can be
/// uploaded directly, skipping the page-capture step entirely.
class ChecklistCaptureScreen extends StatefulWidget {
  const ChecklistCaptureScreen({super.key, required this.machineId});

  final String machineId;

  @override
  State<ChecklistCaptureScreen> createState() => _ChecklistCaptureScreenState();
}

class _ChecklistCaptureScreenState extends State<ChecklistCaptureScreen> {
  final List<File> _pages = [];
  final _picker = ImagePicker();
  bool _busy = false;

  Future<void> _addPage(ImageSource source) async {
    final shot = await _picker.pickImage(source: source, imageQuality: 90);
    if (shot == null) return;
    setState(() => _busy = true);
    final cropped = await ImageCropper().cropImage(
      sourcePath: shot.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Adjust page',
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: 'Adjust page'),
      ],
    );
    setState(() {
      _busy = false;
      if (cropped != null) _pages.add(File(cropped.path));
    });
  }

  Future<void> _rotatePage(int index) async {
    setState(() => _busy = true);
    final cropped = await ImageCropper().cropImage(
      sourcePath: _pages[index].path,
      uiSettings: [
        AndroidUiSettings(toolbarTitle: 'Rotate / crop page'),
        IOSUiSettings(title: 'Rotate / crop page'),
      ],
    );
    setState(() {
      _busy = false;
      if (cropped != null) _pages[index] = File(cropped.path);
    });
  }

  Future<void> _uploadExistingPdf() async {
    final result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result.isEmpty || result.single.path == null || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChecklistPreviewScreen(
          machineId: widget.machineId,
          sourcePdf: File(result.single.path!),
        ),
      ),
    );
  }

  void _goToPreview() {
    if (_pages.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChecklistPreviewScreen(
          machineId: widget.machineId,
          sourcePages: List.of(_pages),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Checklist')),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: _pages.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No pages yet. Capture the completed paper checklist '
                            'with the camera, one page at a time.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _pages.length,
                        onReorder: (oldIndex, newIndex) {
                          setState(() {
                            if (newIndex > oldIndex) newIndex -= 1;
                            final item = _pages.removeAt(oldIndex);
                            _pages.insert(newIndex, item);
                          });
                        },
                        itemBuilder: (context, index) {
                          final page = _pages[index];
                          return Card(
                            key: ValueKey(page.path),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.file(page, width: 48, height: 64, fit: BoxFit.cover),
                              ),
                              title: Text('Page ${index + 1}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.crop_rotate),
                                    onPressed: () => _rotatePage(index),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => setState(() => _pages.removeAt(index)),
                                  ),
                                  const Icon(Icons.drag_handle),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _addPage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Capture page'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _addPage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('From gallery'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _uploadExistingPdf,
                      icon: const Icon(Icons.upload_file_outlined),
                      label: const Text('Upload an existing PDF instead'),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _pages.isEmpty ? null : _goToPreview,
                      child: Text('Continue with ${_pages.length} page(s)'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_busy) const ColoredBox(color: Colors.black26, child: Center(child: CircularProgressIndicator())),
        ],
      ),
    );
  }
}
