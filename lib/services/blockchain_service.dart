import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/blockchain_record.dart';
import 'neon_db_service.dart';

/// BlockchainService — Tamper-proof SHA-256 hash-chain ledger.
/// Matches UML BlockchainService (Fig 8.4): storeHash(data), verify(hash).
class BlockchainService extends GetxService {
  static BlockchainService get to => Get.find<BlockchainService>();

  static const _storageKey = 'blockchain_ledger_v1';
  static const _genesisHash =
      '0000000000000000000000000000000000000000000000000000000000000000';

  final _box = GetStorage();
  final _db = NeonDbService();

  final RxList<BlockchainBlock> blocks = <BlockchainBlock>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadLocal();
    syncFromNeon();
  }

  Future<void> syncFromNeon() async {
    if (!NeonDbService.isConfigured) return;
    try {
      final rows = await _db.query(
        'SELECT * FROM blockchain_ledger ORDER BY block_index ASC',
      );
      if (rows.isNotEmpty) {
        blocks.assignAll(rows.map(BlockchainBlock.fromJson).toList());
        _saveLocal();
      }
    } catch (e) {
      debugPrint('[BlockchainService] Neon pull skipped: $e');
    }
  }

  void _loadLocal() {
    final raw = _box.read(_storageKey);
    if (raw is List) {
      blocks.assignAll(
        raw
            .map((e) => BlockchainBlock.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
    }
  }

  void _saveLocal() {
    _box.write(_storageKey, blocks.map((b) => b.toJson()).toList());
  }

  String _sha256(String input) =>
      sha256.convert(utf8.encode(input)).toString();

  /// Generates a deterministic Blockchain Digital Tourist ID (e.g. DID-IND-8F3A1C90).
  Future<({String digitalId, BlockchainBlock block})> issueDigitalId({
    required String userId,
    required String name,
    required String phone,
    required String nationality,
  }) async {
    final digest = _sha256('$userId|$phone|$nationality|${DateTime.now().millisecondsSinceEpoch}');
    final shortCode = digest.substring(0, 8).toUpperCase();
    final natCode =
        nationality.trim().isEmpty ? 'GLB' : nationality.trim().substring(0, nationality.trim().length >= 3 ? 3 : nationality.trim().length).toUpperCase();
    final digitalId = 'DID-$natCode-$shortCode';

    final block = await storeHash(
      recordType: BlockchainRecordType.digitalId,
      entityId: digitalId,
      summary: 'Issued Digital ID for $name ($nationality)',
      payload: {
        'digitalId': digitalId,
        'userId': userId,
        'name': name,
        'nationality': nationality,
      },
    );
    return (digitalId: digitalId, block: block);
  }

  /// Stores a tamper-proof hash block in the local chain + Neon DB if configured.
  Future<BlockchainBlock> storeHash({
    required BlockchainRecordType recordType,
    required String entityId,
    required String summary,
    required Map<String, dynamic> payload,
  }) async {
    final index = blocks.length;
    final previousHash =
        blocks.isEmpty ? _genesisHash : blocks.last.blockHash;
    final timestamp = DateTime.now().toUtc();
    final payloadHash = _sha256(jsonEncode(payload));
    final blockHash = _sha256(
      '$index|${timestamp.toIso8601String()}|${recordType.name}|$entityId|$payloadHash|$previousHash',
    );

    final block = BlockchainBlock(
      index: index,
      timestamp: timestamp,
      recordType: recordType,
      entityId: entityId,
      summary: summary,
      payloadHash: payloadHash,
      previousHash: previousHash,
      blockHash: blockHash,
    );

    blocks.add(block);
    _saveLocal();

    if (NeonDbService.isConfigured) {
      try {
        await _db.execute(
          '''INSERT INTO blockchain_ledger
             (block_index, record_type, entity_id, payload_hash, previous_hash, block_hash, created_at)
             VALUES (\$1, \$2, \$3, \$4, \$5, \$6, \$7)
             ON CONFLICT (block_index) DO NOTHING''',
          params: [
            block.index,
            block.recordType.name,
            block.entityId,
            block.payloadHash,
            block.previousHash,
            block.blockHash,
            block.timestamp.toIso8601String(),
          ],
        );
      } catch (e) {
        debugPrint('[BlockchainService] Neon sync skipped: $e');
      }
    }

    return block;
  }

  /// Verifies whether [hash] exists in the chain and its link integrity holds.
  bool verifyHash(String hash) {
    final idx = blocks.indexWhere((b) => b.blockHash == hash);
    if (idx == -1) return false;
    return _verifyBlockAt(idx);
  }

  /// Verifies the entire hash chain from genesis to latest block.
  bool verifyChain() {
    for (int i = 0; i < blocks.length; i++) {
      if (!_verifyBlockAt(i)) return false;
    }
    return true;
  }

  bool _verifyBlockAt(int i) {
    final b = blocks[i];
    final expectedPrev = i == 0 ? _genesisHash : blocks[i - 1].blockHash;
    if (b.previousHash != expectedPrev) return false;
    final recomputed = _sha256(
      '${b.index}|${b.timestamp.toUtc().toIso8601String()}|${b.recordType.name}|${b.entityId}|${b.payloadHash}|${b.previousHash}',
    );
    return recomputed == b.blockHash;
  }
}
