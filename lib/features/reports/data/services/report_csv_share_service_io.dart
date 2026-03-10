import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../domain/entities/report_csv_share_outcome.dart';
import '../../domain/services/report_csv_share_service.dart';

const _exportsDirectoryName = 'reports_exports';
const _maxRetainedExports = 5;
const _maxExportAge = Duration(days: 7);

ReportCsvShareService buildReportCsvShareService() {
  return const _IoReportCsvShareService();
}

class _IoReportCsvShareService implements ReportCsvShareService {
  const _IoReportCsvShareService();

  @override
  Future<ReportCsvShareOutcome> shareCsv({
    required String csvContent,
    required String baseFileName,
    String? subject,
    String? text,
    ShareAnchorBounds? shareAnchorBounds,
  }) async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      developer.log(
        'Partilha nativa de CSV indisponível em ${Platform.operatingSystem}; a usar fallback.',
        name: 'ReportCsvShareService',
      );
      return ReportCsvShareOutcome.fallbackRequired;
    }

    try {
      final exportsDirectory = await _ensureExportsDirectory();
      _pruneExportsDirectory(exportsDirectory);
      final file = _writeCsvFile(
        directory: exportsDirectory,
        csvContent: csvContent,
        baseFileName: baseFileName,
      );
      final shareResult = await Share.shareXFiles(
        <XFile>[XFile(file.path, mimeType: 'text/csv')],
        subject: subject,
        text: text,
        sharePositionOrigin: _toRect(shareAnchorBounds),
      );
      final outcome = _mapOutcome(shareResult.status);
      developer.log(
        'Exportação CSV enviada para share sheet.',
        name: 'ReportCsvShareService',
        error: <String, Object?>{
          'status': shareResult.status.name,
          'filePath': file.path,
        },
      );
      return outcome;
    } on MissingPluginException catch (error, stackTrace) {
      developer.log(
        'Plugin de partilha indisponível; a usar fallback.',
        name: 'ReportCsvShareService',
        error: error,
        stackTrace: stackTrace,
      );
      return ReportCsvShareOutcome.fallbackRequired;
    } on PlatformException catch (error, stackTrace) {
      if (_isUnsupportedPlatformException(error)) {
        developer.log(
          'Partilha de ficheiros indisponível na plataforma; a usar fallback.',
          name: 'ReportCsvShareService',
          error: error,
          stackTrace: stackTrace,
        );
        return ReportCsvShareOutcome.fallbackRequired;
      }
      developer.log(
        'Falha ao partilhar CSV.',
        name: 'ReportCsvShareService',
        error: error,
        stackTrace: stackTrace,
      );
      return ReportCsvShareOutcome.failed;
    } catch (error, stackTrace) {
      if (error is UnimplementedError) {
        developer.log(
          'Partilha de ficheiros não implementada; a usar fallback.',
          name: 'ReportCsvShareService',
          error: error,
          stackTrace: stackTrace,
        );
        return ReportCsvShareOutcome.fallbackRequired;
      }
      developer.log(
        'Falha inesperada ao partilhar CSV.',
        name: 'ReportCsvShareService',
        error: error,
        stackTrace: stackTrace,
      );
      return ReportCsvShareOutcome.failed;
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
    if (entity is! File || !entity.path.toLowerCase().endsWith('.csv')) {
      continue;
    }
    try {
      final stat = entity.statSync();
      snapshots.add(
        _ExportFileSnapshot(
          file: entity,
          modifiedAt: stat.modified,
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao inspecionar ficheiro temporário de CSV.',
        name: 'ReportCsvShareService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  snapshots.sort(
    (left, right) => right.modifiedAt.compareTo(left.modifiedAt),
  );

  for (var index = 0; index < snapshots.length; index++) {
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
        'Falha ao limpar ficheiro temporário de CSV.',
        name: 'ReportCsvShareService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

File _writeCsvFile({
  required Directory directory,
  required String csvContent,
  required String baseFileName,
}) {
  final timestamp = _buildTimestamp(DateTime.now());
  final sanitizedBaseFileName = _sanitizeBaseFileName(baseFileName);
  final file = File(
    '${directory.path}${Platform.pathSeparator}$sanitizedBaseFileName-$timestamp.csv',
  );
  final bytes = utf8.encode('\uFEFF$csvContent');
  file.writeAsBytesSync(bytes, flush: true);
  return file;
}

ReportCsvShareOutcome _mapOutcome(ShareResultStatus status) {
  switch (status) {
    case ShareResultStatus.success:
      return ReportCsvShareOutcome.shared;
    case ShareResultStatus.dismissed:
      return ReportCsvShareOutcome.dismissed;
    case ShareResultStatus.unavailable:
      return ReportCsvShareOutcome.sharedUnknown;
  }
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

bool _isUnsupportedPlatformException(PlatformException error) {
  final code = error.code.toLowerCase();
  final message = (error.message ?? '').toLowerCase();
  return code.contains('missing_plugin') ||
      code.contains('unsupported') ||
      code.contains('unavailable') ||
      message.contains('not been implemented') ||
      message.contains('not implemented') ||
      message.contains('unsupported') ||
      message.contains('unavailable');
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
