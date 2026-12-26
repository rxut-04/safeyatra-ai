enum BlockchainRecordType {
  digitalId,
  incidentCreate,
  incidentUpdate,
  incidentClose,
}

class BlockchainBlock {
  final int index;
  final DateTime timestamp;
  final BlockchainRecordType recordType;
  final String entityId;
  final String summary;
  final String payloadHash;
  final String previousHash;
  final String blockHash;

  const BlockchainBlock({
    required this.index,
    required this.timestamp,
    required this.recordType,
    required this.entityId,
    required this.summary,
    required this.payloadHash,
    required this.previousHash,
    required this.blockHash,
  });

  factory BlockchainBlock.fromJson(Map<String, dynamic> json) {
    final typeStr =
        json['recordType']?.toString() ?? json['record_type']?.toString() ?? '';
    return BlockchainBlock(
      index: (json['index'] ?? json['block_index'] ?? 0) as int,
      timestamp: DateTime.tryParse(
            json['timestamp']?.toString() ?? json['created_at']?.toString() ?? '',
          ) ??
          DateTime.now(),
      recordType: BlockchainRecordType.values.firstWhere(
        (t) => t.name == typeStr,
        orElse: () => BlockchainRecordType.incidentCreate,
      ),
      entityId: json['entityId']?.toString() ?? json['entity_id']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      payloadHash:
          json['payloadHash']?.toString() ?? json['payload_hash']?.toString() ?? '',
      previousHash:
          json['previousHash']?.toString() ?? json['previous_hash']?.toString() ?? '',
      blockHash:
          json['blockHash']?.toString() ?? json['block_hash']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'index': index,
        'timestamp': timestamp.toIso8601String(),
        'recordType': recordType.name,
        'entityId': entityId,
        'summary': summary,
        'payloadHash': payloadHash,
        'previousHash': previousHash,
        'blockHash': blockHash,
      };
}
