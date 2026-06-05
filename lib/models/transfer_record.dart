enum TransferDirection { sent, received }
enum TransferStatus { completed, failed, inProgress }
enum ConnectionType { direct, relay }

class TransferRecord {
  final String id;
  final String peerName;
  final String fileName;
  final int sizeBytes;
  final TransferDirection direction;
  final TransferStatus status;
  final DateTime timestamp;
  final ConnectionType? connectionType;

  const TransferRecord({
    required this.id,
    required this.peerName,
    required this.fileName,
    required this.sizeBytes,
    required this.direction,
    required this.status,
    required this.timestamp,
    this.connectionType,
  });

  String get formattedSize {
    if (sizeBytes >= 1024 * 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    } else if (sizeBytes >= 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else if (sizeBytes >= 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '$sizeBytes B';
  }

  String get relativeTime {
    final now = DateTime.now();
    final diff = now.difference(timestamp);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[timestamp.weekday - 1];
  }

  String get fileExtension => fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';
}
