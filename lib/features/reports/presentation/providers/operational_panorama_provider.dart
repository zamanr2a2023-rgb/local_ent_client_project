import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/helpers/operational_report_aggregation.dart';
import '../../domain/entities/operational_report_group_row.dart';
import '../../domain/entities/operational_report_summary.dart';
import '../../domain/entities/panorama_mode.dart';
import 'trip_explorer_controller.dart';

class OperationalPanoramaView {
  const OperationalPanoramaView({
    required this.summary,
    required this.groupRows,
  });

  final OperationalReportSummary summary;
  final List<OperationalReportGroupRow> groupRows;
}

final panoramaModeProvider = StateProvider<PanoramaMode>((ref) {
  return PanoramaMode.detail;
});

final operationalPanoramaViewProvider = Provider<OperationalPanoramaView>((
  ref,
) {
  final mode = ref.watch(panoramaModeProvider);
  final state = ref.watch(tripExplorerControllerProvider);
  final summary = buildOperationalReportSummary(state.visibleRecords);
  final groupRows = mode == PanoramaMode.detail
      ? const <OperationalReportGroupRow>[]
      : buildOperationalReportGroupRows(
          records: state.visibleRecords,
          mode: mode,
        );
  return OperationalPanoramaView(summary: summary, groupRows: groupRows);
});
