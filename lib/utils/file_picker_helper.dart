import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:enough_mail/enough_mail.dart';

class FilePickerHelper {
  // Pick a single file
  static Future<File?> pick_single_file({
    String? dialog_title,
    String? initial_directory,
    List<String>? allowed_extensions,
    bool allow_multiple = false,
    bool with_data = false,
    bool with_read_stream = false,
    bool lock_parent_window = false,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: allow_multiple,
        withData: with_data,
        withReadStream: with_read_stream,
        lockParentWindow: lock_parent_window,
        dialogTitle: dialog_title,
        initialDirectory: initial_directory,
        allowedExtensions: allowed_extensions,
      );

      if (result != null && result.files.isNotEmpty) {
        final platform_file = result.files.first;
        if (platform_file.path != null) {
          return File(platform_file.path!);
        }
      }
      return null;
    } catch (e) {
      print('Error picking single file: $e');
      return null;
    }
  }

  // Pick multiple files
  static Future<List<File>> pick_multiple_files({
    String? dialog_title,
    String? initial_directory,
    List<String>? allowed_extensions,
    bool with_data = false,
    bool with_read_stream = false,
    bool lock_parent_window = false,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: true,
        withData: with_data,
        withReadStream: with_read_stream,
        lockParentWindow: lock_parent_window,
        dialogTitle: dialog_title,
        initialDirectory: initial_directory,
        allowedExtensions: allowed_extensions,
      );

      final files = <File>[];
      if (result != null) {
        for (final platform_file in result.files) {
          if (platform_file.path != null) {
            files.add(File(platform_file.path!));
          }
        }
      }
      return files;
    } catch (e) {
      print('Error picking multiple files: $e');
      return [];
    }
  }

  // Pick images
  static Future<List<File>> pick_images({
    String? dialog_title,
    String? initial_directory,
    bool allow_multiple = true,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: allow_multiple,
        dialogTitle: dialog_title,
        initialDirectory: initial_directory,
      );

      final files = <File>[];
      if (result != null) {
        for (final platform_file in result.files) {
          if (platform_file.path != null) {
            files.add(File(platform_file.path!));
          }
        }
      }
      return files;
    } catch (e) {
      print('Error picking images: $e');
      return [];
    }
  }

  // Pick documents
  static Future<List<File>> pick_documents({
    String? dialog_title,
    String? initial_directory,
    bool allow_multiple = true,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowMultiple: allow_multiple,
        dialogTitle: dialog_title,
        initialDirectory: initial_directory,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'rtf'],
      );

      final files = <File>[];
      if (result != null) {
        for (final platform_file in result.files) {
          if (platform_file.path != null) {
            files.add(File(platform_file.path!));
          }
        }
      }
      return files;
    } catch (e) {
      print('Error picking documents: $e');
      return [];
    }
  }

  // Pick audio files
  static Future<List<File>> pick_audio_files({
    String? dialog_title,
    String? initial_directory,
    bool allow_multiple = true,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: allow_multiple,
        dialogTitle: dialog_title,
        initialDirectory: initial_directory,
      );

      final files = <File>[];
      if (result != null) {
        for (final platform_file in result.files) {
          if (platform_file.path != null) {
            files.add(File(platform_file.path!));
          }
        }
      }
      return files;
    } catch (e) {
      print('Error picking audio files: $e');
      return [];
    }
  }

  // Pick video files
  static Future<List<File>> pick_video_files({
    String? dialog_title,
    String? initial_directory,
    bool allow_multiple = true,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: allow_multiple,
        dialogTitle: dialog_title,
        initialDirectory: initial_directory,
      );

      final files = <File>[];
      if (result != null) {
        for (final platform_file in result.files) {
          if (platform_file.path != null) {
            files.add(File(platform_file.path!));
          }
        }
      }
      return files;
    } catch (e) {
      print('Error picking video files: $e');
      return [];
    }
  }

  // Pick archive files
  static Future<List<File>> pick_archive_files({
    String? dialog_title,
    String? initial_directory,
    bool allow_multiple = true,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowMultiple: allow_multiple,
        dialogTitle: dialog_title,
        initialDirectory: initial_directory,
        allowedExtensions: ['zip', 'rar', '7z', 'tar', 'gz'],
      );

      final files = <File>[];
      if (result != null) {
        for (final platform_file in result.files) {
          if (platform_file.path != null) {
            files.add(File(platform_file.path!));
          }
        }
      }
      return files;
    } catch (e) {
      print('Error picking archive files: $e');
      return [];
    }
  }

  // Get file information
  static Future<Map<String, dynamic>?> get_file_info(File file) async {
    try {
      if (!await file.exists()) {
        return null;
      }

      final stat = await file.stat();
      final mime_type = _get_mime_type(file.path);
      
      return {
        'name': file.path.split('/').last,
        'path': file.path,
        'size': stat.size,
        'modified': stat.modified,
        'mime_type': mime_type,
        'extension': file.path.split('.').last.toLowerCase(),
      };
    } catch (e) {
      print('Error getting file info: $e');
      return null;
    }
  }

  // Convert file to MimePart for email attachments
  static Future<MimePart?> file_to_mime_part(File file) async {
    try {
      final file_info = await get_file_info(file);
      if (file_info == null) {
        return null;
      }

      // For now, return null since the MimePart API is complex
      // This will be implemented when we understand the current enough_mail API
      print('MimePart creation not yet implemented in current version');
      return null;
    } catch (e) {
      print('Error creating MimePart: $e');
      return null;
    }
  }

  // Validate attachment file
  static bool validate_attachment_file(File file, {int max_size = 10 * 1024 * 1024}) {
    try {
      if (!file.existsSync()) {
        return false;
      }

      final stat = file.statSync();
      if (stat.size > max_size) {
        return false;
      }

      // Check for dangerous extensions
      final dangerous_extensions = [
        'exe', 'bat', 'cmd', 'com', 'pif', 'scr', 'vbs', 'js', 'jar',
        'msi', 'dll', 'sys', 'drv', 'ocx', 'cpl', 'hta', 'wsf', 'wsh'
      ];

      final extension = file.path.split('.').last.toLowerCase();
      if (dangerous_extensions.contains(extension)) {
        return false;
      }

      return true;
    } catch (e) {
      print('Error validating attachment file: $e');
      return false;
    }
  }

  // Get attachment preview
  static Future<String?> get_attachment_preview(File file) async {
    try {
      final file_info = await get_file_info(file);
      if (file_info == null) {
        return null;
      }

      final extension = file_info['extension'] as String;
      final size = file_info['size'] as int;
      
      if (is_image_file(file)) {
        return '📷 Image file (${_format_file_size(size)})';
      } else if (is_document_file(file)) {
        return '📄 Document (${_format_file_size(size)})';
      } else if (is_audio_file(file)) {
        return '🎵 Audio file (${_format_file_size(size)})';
      } else if (is_video_file(file)) {
        return '🎬 Video file (${_format_file_size(size)})';
      } else if (is_archive_file(file)) {
        return '📦 Archive file (${_format_file_size(size)})';
      } else {
        return '📎 File (${_format_file_size(size)})';
      }
    } catch (e) {
      print('Error getting attachment preview: $e');
      return null;
    }
  }

  // Check if file is an image
  static bool is_image_file(File file) {
    try {
      final file_info = get_file_info(file);
      if (file_info == null) return false;
      
      // Since get_file_info returns a Future, we can't access it synchronously
      // For now, check by file extension
      final extension = file.path.split('.').last.toLowerCase();
      return ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(extension);
    } catch (e) {
      return false;
    }
  }

  // Check if file is a document
  static bool is_document_file(File file) {
    try {
      final file_info = get_file_info(file);
      if (file_info == null) return false;
      
      // Since get_file_info returns a Future, we can't access it synchronously
      // For now, check by file extension
      final extension = file.path.split('.').last.toLowerCase();
      return ['pdf', 'doc', 'docx', 'txt', 'rtf'].contains(extension);
    } catch (e) {
      return false;
    }
  }

  // Check if file is audio
  static bool is_audio_file(File file) {
    try {
      final file_info = get_file_info(file);
      if (file_info == null) return false;
      
      // Since get_file_info returns a Future, we can't access it synchronously
      // For now, check by file extension
      final extension = file.path.split('.').last.toLowerCase();
      return ['mp3', 'wav', 'aac', 'ogg', 'flac'].contains(extension);
    } catch (e) {
      return false;
    }
  }

  // Check if file is video
  static bool is_video_file(File file) {
    try {
      final file_info = get_file_info(file);
      if (file_info == null) return false;
      
      // Since get_file_info returns a Future, we can't access it synchronously
      // For now, check by file extension
      final extension = file.path.split('.').last.toLowerCase();
      return ['mp4', 'avi', 'mov', 'wmv', 'flv', 'mkv'].contains(extension);
    } catch (e) {
      return false;
    }
  }

  // Check if file is archive
  static bool is_archive_file(File file) {
    try {
      final file_info = get_file_info(file);
      if (file_info == null) return false;
      
      // Since get_file_info returns a Future, we can't access it synchronously
      // For now, check by file extension
      final extension = file.path.split('.').last.toLowerCase();
      return ['zip', 'rar', '7z', 'tar', 'gz'].contains(extension);
    } catch (e) {
      return false;
    }
  }

  // Get file type category
  static String _get_file_type(File file) {
    if (is_image_file(file)) return 'image';
    if (is_document_file(file)) return 'document';
    if (is_audio_file(file)) return 'audio';
    if (is_video_file(file)) return 'video';
    if (is_archive_file(file)) return 'archive';
    return 'other';
  }

  // Get MIME type from file extension
  static String _get_mime_type(String file_path) {
    final extension = file_path.split('.').last.toLowerCase();
    
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'txt':
        return 'text/plain';
      case 'mp3':
        return 'audio/mpeg';
      case 'wav':
        return 'audio/wav';
      case 'mp4':
        return 'video/mp4';
      case 'avi':
        return 'video/x-msvideo';
      case 'zip':
        return 'application/zip';
      case 'rar':
        return 'application/x-rar-compressed';
      default:
        return 'application/octet-stream';
    }
  }

  // Format file size
  static String _format_file_size(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
} 