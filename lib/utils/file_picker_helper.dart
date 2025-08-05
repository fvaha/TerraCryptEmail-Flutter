import 'dart:io';
import 'package:flutter/foundation.dart';

// Import file_picker for all platforms
import 'package:file_picker/file_picker.dart';
import 'package:file_selector/file_selector.dart';

class FilePickerHelper {
  static Future<List<String>?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    if (kIsWeb) {
      // Web platform - use a simple approach
      return _pickFilesWeb(
        dialogTitle: dialogTitle,
        allowedExtensions: allowedExtensions,
        allowMultiple: allowMultiple,
      );
    } else if (Platform.isAndroid || Platform.isIOS) {
      // Mobile platforms
      return _pickFilesMobile(
        dialogTitle: dialogTitle,
        allowedExtensions: allowedExtensions,
        allowMultiple: allowMultiple,
      );
    } else {
      // Desktop platforms (Windows, macOS, Linux)
      return _pickFilesDesktop(
        dialogTitle: dialogTitle,
        initialDirectory: initialDirectory,
        allowedExtensions: allowedExtensions,
        allowMultiple: allowMultiple,
      );
    }
  }

  static Future<List<String>?> _pickFilesMobile({
    String? dialogTitle,
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: allowMultiple,
        allowedExtensions: allowedExtensions,
        dialogTitle: dialogTitle,
      );

      if (result != null && result.files.isNotEmpty) {
        return result.files.map((file) => file.path ?? '').where((path) => path.isNotEmpty).toList();
      }
      return null;
    } catch (e) {
      print('Error picking files on mobile: $e');
      return null;
    }
  }

  static Future<List<String>?> _pickFilesWeb({
    String? dialogTitle,
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    try {
      // For web, we'll use a simple HTML file input approach
      // This is a placeholder - in a real app, you might want to use a different approach
      print('File picking on web is not fully implemented yet');
      return null;
    } catch (e) {
      print('Error picking files on web: $e');
      return null;
    }
  }

  static Future<List<String>?> _pickFilesDesktop({
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    try {
      final typeGroup = XTypeGroup(
        label: 'All Files',
        extensions: allowedExtensions ?? ['*'],
      );

      final List<XFile> files = allowMultiple
          ? await openFiles(
              acceptedTypeGroups: [typeGroup],
              initialDirectory: initialDirectory,
            )
          : [await openFile(
              acceptedTypeGroups: [typeGroup],
              initialDirectory: initialDirectory,
            )].where((file) => file != null).cast<XFile>().toList();

      return files.map((file) => file.path).toList();
    } catch (e) {
      print('Error picking files on desktop: $e');
      return null;
    }
  }
} 