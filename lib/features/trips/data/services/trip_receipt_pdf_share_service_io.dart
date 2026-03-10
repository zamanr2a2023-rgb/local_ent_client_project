import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../domain/entities/trip_receipt_pdf_document.dart';
import '../../domain/entities/trip_receipt_pdf_share_outcome.dart';
import '../../domain/services/trip_receipt_pdf_share_service.dart';

const _exportsDirectoryName = 'trip_receipt_exports';
const _maxRetainedExports = 5;
const _maxExportAge = Duration(days: 7);

TripReceiptPdfShareService buildTripReceiptPdfShareService() {
  return const _IoTripReceiptPdfShareService();
}

class _IoTripReceiptPdfShareService implements TripReceiptPdfShareService {
  const _IoTripReceiptPdfShareService();

  @override
  Future<TripReceiptPdfShareOutcome> shareReceiptPdf({
    required TripReceiptPdfDocument document,
    required String baseFileName,
    String? subject,
    ShareAnchorBounds? shareAnchorBounds,
  }) async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      developer.log(
        'Partilha nativa de PDF indisponível em ${Platform.operatingSystem}.',
        name: 'TripReceiptPdfShareService',
      );
      return TripReceiptPdfShareOutcome.failed;
    }

    try {
      final exportsDirectory = await _ensureExportsDirectory();
      _pruneExportsDirectory(exportsDirectory);
      final file = await _writePdfFile(
        directory: exportsDirectory,
        document: document,
        baseFileName: baseFileName,
      );
      final shareResult = await Share.shareXFiles(
        <XFile>[XFile(file.path, mimeType: 'application/pdf')],
        subject: subject,
        sharePositionOrigin: _toRect(shareAnchorBounds),
      );
      final outcome = _mapOutcome(shareResult.status);
      developer.log(
        'Recibo PDF enviado para share sheet.',
        name: 'TripReceiptPdfShareService',
        error: <String, Object?>{
          'status': shareResult.status.name,
          'filePath': file.path,
        },
      );
      return outcome;
    } on MissingPluginException catch (error, stackTrace) {
      developer.log(
        'Plugin de partilha de PDF indisponível.',
        name: 'TripReceiptPdfShareService',
        error: error,
        stackTrace: stackTrace,
      );
      return TripReceiptPdfShareOutcome.failed;
    } on PlatformException catch (error, stackTrace) {
      developer.log(
        'Falha ao partilhar recibo PDF.',
        name: 'TripReceiptPdfShareService',
        error: error,
        stackTrace: stackTrace,
      );
      return TripReceiptPdfShareOutcome.failed;
    } catch (error, stackTrace) {
      developer.log(
        'Falha inesperada ao exportar recibo PDF.',
        name: 'TripReceiptPdfShareService',
        error: error,
        stackTrace: stackTrace,
      );
      return TripReceiptPdfShareOutcome.failed;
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
    if (entity is! File || !entity.path.toLowerCase().endsWith('.pdf')) {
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
        'Falha ao inspecionar ficheiro temporário de recibo.',
        name: 'TripReceiptPdfShareService',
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
        'Falha ao limpar ficheiro temporário de recibo.',
        name: 'TripReceiptPdfShareService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

Future<File> _writePdfFile({
  required Directory directory,
  required TripReceiptPdfDocument document,
  required String baseFileName,
}) async {
  final pdf = pw.Document();
  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) {
        return <pw.Widget>[
          pw.Text(
            document.title,
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            '${document.referenceLabel}: ${document.referenceValue}',
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 4),
          pw.Text(document.dateLabel, style: const pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 20),
          _buildAddressBlock(
            label: document.pickupLabel,
            value: document.pickupValue,
          ),
          pw.SizedBox(height: 12),
          _buildAddressBlock(
            label: document.destinationLabel,
            value: document.destinationValue,
          ),
          if (document.note != null && document.note!.trim().isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              color: PdfColors.grey200,
              child: pw.Text(
                document.note!,
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
          ],
          pw.SizedBox(height: 20),
          ...document.lineItems.map(_buildLineItem),
        ];
      },
    ),
  );
  final timestamp = _buildTimestamp(DateTime.now());
  final sanitizedBaseFileName = _sanitizeBaseFileName(baseFileName);
  final file = File(
    '${directory.path}${Platform.pathSeparator}$sanitizedBaseFileName-$timestamp.pdf',
  );
  await file.writeAsBytes(await pdf.save(), flush: true);
  return file;
}

pw.Widget _buildAddressBlock({
  required String label,
  required String value,
}) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: <pw.Widget>[
      pw.Text(
        label,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.grey700,
        ),
      ),
      pw.SizedBox(height: 4),
      pw.Text(value, style: const pw.TextStyle(fontSize: 11)),
    ],
  );
}

pw.Widget _buildLineItem(TripReceiptPdfLineItem item) {
  final valueStyle = item.isHighlighted
      ? pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.blue700,
        )
      : const pw.TextStyle(fontSize: 11);
  final labelStyle = item.isHighlighted
      ? pw.TextStyle(
          fontSize: 11,
          fontWeight: pw.FontWeight.bold,
        )
      : pw.TextStyle(
          fontSize: 11,
          color: PdfColors.grey700,
        );
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 8),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: <pw.Widget>[
        pw.Expanded(
          child: pw.Text(
            item.label,
            style: labelStyle,
          ),
        ),
        pw.SizedBox(width: 16),
        pw.Text(
          item.value,
          style: valueStyle,
          textAlign: pw.TextAlign.right,
        ),
      ],
    ),
  );
}

TripReceiptPdfShareOutcome _mapOutcome(ShareResultStatus status) {
  switch (status) {
    case ShareResultStatus.success:
      return TripReceiptPdfShareOutcome.shared;
    case ShareResultStatus.dismissed:
      return TripReceiptPdfShareOutcome.dismissed;
    case ShareResultStatus.unavailable:
      return TripReceiptPdfShareOutcome.sharedUnknown;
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

String _buildTimestamp(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  final second = value.second.toString().padLeft(2, '0');
  return '${value.year}$month$day-$hour$minute$second';
}

String _sanitizeBaseFileName(String value) {
  final sanitized = value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp('-+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
  if (sanitized.isEmpty) {
    return 'recibo-viagem';
  }
  return sanitized;
}

class _ExportFileSnapshot {
  const _ExportFileSnapshot({
    required this.file,
    required this.modifiedAt,
  });

  final File file;
  final DateTime modifiedAt;
}
