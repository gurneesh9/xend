import 'package:flutter/material.dart';
import '../theme/colors.dart';

class FileIcon extends StatelessWidget {
  final String extension;
  final double size;

  const FileIcon({super.key, required this.extension, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _iconForExt(extension);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.cardBorder, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }

  (IconData, Color) _iconForExt(String ext) {
    switch (ext.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'webp':
        return (Icons.image_outlined, Colors.green.shade600);
      case 'mp4':
      case 'mov':
      case 'avi':
      case 'mkv':
        return (Icons.play_circle_outline, AppColors.orange);
      case 'pdf':
        return (Icons.description_outlined, AppColors.textSecondary);
      case 'zip':
      case 'tar':
      case 'gz':
        return (Icons.folder_zip_outlined, AppColors.primary);
      default:
        return (Icons.insert_drive_file_outlined, AppColors.textSecondary);
    }
  }
}
