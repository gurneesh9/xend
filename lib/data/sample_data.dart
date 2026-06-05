import '../models/contact.dart';
import '../models/transfer_record.dart';

final sampleContacts = [
  const Contact(id: '1', name: 'Alice', fingerprint: 'MANGO-4471-FLUX-9912', isOnline: true),
  const Contact(id: '2', name: 'Bob', fingerprint: 'STORM-2291-ECHO-4478', isOnline: false),
  const Contact(id: '3', name: 'Charlie', fingerprint: 'RIVER-8812-NOVA-3390', isOnline: false),
  const Contact(id: '4', name: 'Dara Yu', fingerprint: 'PIXEL-6634-BOLT-1129', isOnline: true),
];

final sampleTransfers = [
  TransferRecord(
    id: '1',
    peerName: 'Alice',
    fileName: 'photo.jpg',
    sizeBytes: 2300000,
    direction: TransferDirection.sent,
    status: TransferStatus.completed,
    timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
    connectionType: ConnectionType.direct,
  ),
  TransferRecord(
    id: '2',
    peerName: 'Bob',
    fileName: 'video.mp4',
    sizeBytes: 847000000,
    direction: TransferDirection.sent,
    status: TransferStatus.completed,
    timestamp: DateTime.now().subtract(const Duration(hours: 26)),
    connectionType: ConnectionType.direct,
  ),
  TransferRecord(
    id: '3',
    peerName: 'Dara Yu',
    fileName: 'deck.pdf',
    sizeBytes: 14200000,
    direction: TransferDirection.received,
    status: TransferStatus.completed,
    timestamp: DateTime.now().subtract(const Duration(days: 3)),
    connectionType: ConnectionType.relay,
  ),
];
