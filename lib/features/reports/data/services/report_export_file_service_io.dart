import 'dart:developer' as developer;
import 'dart:io';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../domain/entities/report_export_file_outcome.dart';
import '../../domain/services/report_export_file_service.dart';

const _exportsDirectoryName = 'reports_exports';
const _maxRetainedExports = 8;
const _maxExportAge = Duration(days: 7);

ReportExportFileService buildReportExportFileService() {
  return const _IoReportExportFileService();
}

class _IoReportExportFileService implements ReportExportFileService {
  const _IoReportExportFileService();

  @override
  Future<ReportExportFileOutcome> exportFile({
    required Uint8List bytes,
    required String baseFileName,
    required String fileExtension,
    required String mimeType,
    String? subject,
    String? text,
    ShareAnchorBounds? shareAnchorBounds,
  }) async {
    final sanitizedBaseFileName = _sanitizeBaseFileName(baseFileName);
    if (Platform.isAndroid || Platform.isIOS) {
      return _shareOnMobile(
        bytes: bytes,
        baseFileName: sanitizedBaseFileName,
        fileExtension: fileExtension,
        mimeType: mimeType,
        subject: subject,
        text: text,
        shareAnchorBounds: shareAnchorBounds,
      );
    }
    try {
      await FileSaver.instance.saveFile(
        name: sanitizedBaseFileName,
        bytes: bytes,
        fileExtension: fileExtension,
        mimeType: MimeType.custom,
        customMimeType: mimeType,
      );
      developer.log(
        'Relatório exportado para ficheiro local.',
        name: 'ReportExportFileService',
        error: {'fileExtension': fileExtension, 'baseFileName': baseFileName},
      );
      return ReportExportFileOutcome.saved;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao exportar relatório em ambiente desktop.',
        name: 'ReportExportFileService',
        error: error,
        stackTrace: stackTrace,
      );
      return ReportExportFileOutcome.failed;
    }
  }

  Future<ReportExportFileOutcome> _shareOnMobile({
    required Uint8List bytes,
    required String baseFileName,
    required String fileExtension,
    required String mimeType,
    String? subject,
    String? text,
    ShareAnchorBounds? shareAnchorBounds,
  }) async {
    try {
      final exportsDirectory = await _ensureExportsDirectory();
      _pruneExportsDirectory(exportsDirectory);
      final file = await _writeExportFile(
        directory: exportsDirectory,
        bytes: bytes,
        baseFileName: baseFileName,
        fileExtension: fileExtension,
      );
      final shareResult = await Share.shareXFiles(
        <XFile>[XFile(file.path, mimeType: mimeType)],
        subject: subject,
        text: text,
        sharePositionOrigin: _toRect(shareAnchorBounds),
      );
      developer.log(
        'Relatório enviado para share sheet nativa.',
        name: 'ReportExportFileService',
        error: {'status': shareResult.status.name, 'filePath': file.path},
      );
      return switch (shareResult.status) {
        ShareResultStatus.success => ReportExportFileOutcome.shared,
        ShareResultStatus.dismissed => ReportExportFileOutcome.dismissed,
        ShareResultStatus.unavailable => ReportExportFileOutcome.sharedUnknown,
      };
    } on MissingPluginException catch (error, stackTrace) {
      developer.log(
        'Plugin de exportação móvel indisponível.',
        name: 'ReportExportFileService',
        error: error,
        stackTrace: stackTrace,
      );
      return ReportExportFileOutcome.failed;
    } on PlatformException catch (error, stackTrace) {
      developer.log(
        'Falha de plataforma ao exportar relatório.',
        name: 'ReportExportFileService',
        error: error,
        stackTrace: stackTrace,
      );
      return ReportExportFileOutcome.failed;
    } catch (error, stackTrace) {
      developer.log(
        'Falha inesperada ao exportar relatório.',
        name: 'ReportExportFileService',
        error: error,
        stackTrace: stackTrace,
      );
      return ReportExportFileOutcome.failed;
    }
  }
}

Future<Directory> _ensureExportsDirectory() async {
  final temporaryDirectory = await getTemporaryDirectory();
  final exportsDirectory = Directory(
    '${temporaryDirectory.path}${Platform.pathSeparator}$_exportsDirectoryName',
  );
  if (!exportsDirectory.existsSync()) {
    exportsDirectory.createSync(recursive: true);
  }
  return exportsDirectory;
}

void _pruneExportsDirectory(Directory directory) {
  final snapshots = <_ExportFileSnapshot>[];
  final now = DateTime.now();

  for (final entity in directory.listSync(followLinks: false)) {
    if (entity is! File) {
      continue;
    }
    try {
      final stat = entity.statSync();
      snapshots.add(
        _ExportFileSnapshot(file: entity, modifiedAt: stat.modified),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao inspecionar ficheiro temporário de exportação.',
        name: 'ReportExportFileService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  snapshots.sort((left, right) => right.modifiedAt.compareTo(left.modifiedAt));
  for (var index = 0; index < snapshots.length; index += 1) {
    final snapshot = snapshots[index];
    final isExpired = now.difference(snapshot.modifiedAt) > _maxExportAge;
    final exceedsRetention = index >= _maxRetainedExports;
    if (!isExpired && !exceedsRetention) {
      continue;
    }
    try {
      snapshot.file.deleteSync();
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao limpar ficheiro temporário de exportação.',
        name: 'ReportExportFileService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

Future<File> _writeExportFile({
  required Directory directory,
  required Uint8List bytes,
  required String baseFileName,
  required String fileExtension,
}) async {
  final timestamp = _buildTimestamp(DateTime.now());
  final file = File(
    '${directory.path}${Platform.pathSeparator}$baseFileName-$timestamp.$fileExtension',
  );
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

Rect? _toRect(ShareAnchorBounds? shareAnchorBounds) {
  if (shareAnchorBounds == null) {
    return null;
  }
  return Rect.fromLTWH(
    shareAnchorBounds.left,
    shareAnchorBounds.top,
    shareAnchorBounds.width,
    shareAnchorBounds.height,
  );
}

String _sanitizeBaseFileName(String baseFileName) {
  final sanitized = baseFileName
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9_-]+'), '-')
      .replaceAll(RegExp('-+'), '-')
      .replaceAll(RegExp('^-|-\$'), '');
  return sanitized.isEmpty ? 'relatorios' : sanitized;
}

String _buildTimestamp(DateTime dateTime) {
  return '${dateTime.year.toString().padLeft(4, '0')}'
      '${dateTime.month.toString().padLeft(2, '0')}'
      '${dateTime.day.toString().padLeft(2, '0')}-'
      '${dateTime.hour.toString().padLeft(2, '0')}'
      '${dateTime.minute.toString().padLeft(2, '0')}'
      '${dateTime.second.toString().padLeft(2, '0')}';
}

class _ExportFileSnapshot {
  const _ExportFileSnapshot({
    required this.file,
    required this.modifiedAt,
  });

  final File file;
  final DateTime modifiedAt;
}
