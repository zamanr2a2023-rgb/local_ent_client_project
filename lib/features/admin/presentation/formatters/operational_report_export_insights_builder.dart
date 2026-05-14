import '../../../../features/reports/domain/entities/operational_report_group_row.dart';
import '../../../../features/reports/domain/entities/operational_report_summary.dart';
import '../../../../features/reports/domain/entities/panorama_mode.dart';
import '../../../../features/reports/domain/entities/report_export_document.dart';
import '../../../../features/reports/domain/entities/trip_explorer_record.dart';
import '../../../../features/trips/domain/entities/trip_state.dart';
import 'report_identity_presenter.dart';

class OperationalReportExportInsightsBuilder {
  const OperationalReportExportInsightsBuilder();

  static const ReportIdentityPresenter _identityPresenter =
      ReportIdentityPresenter();

  List<ReportExportSection> build({
    required OperationalReportSummary summary,
    required List<OperationalReportGroupRow> groupRows,
    required List<TripExplorerRecord> records,
    required PanoramaMode mode,
    required String selectedEntity,
    required String filtersApplied,
    required bool isDatasetComplete,
  }) {
    return [
      ReportExportSection(
        title: 'Resumo executivo',
        columns: _summaryColumns,
        rows: _summaryRows(
          summary: summary,
          records: records,
          mode: mode,
          selectedEntity: selectedEntity,
          filtersApplied: filtersApplied,
          isDatasetComplete: isDatasetComplete,
        ),
      ),
      ReportExportSection(
        title: 'Pontos de atenção',
        columns: _attentionColumns,
        rows: _attentionRows(summary: summary, records: records),
      ),
      ReportExportSection(
        title: 'Top operacional',
        columns: _topColumns,
        rows: _topRows(groupRows: groupRows, records: records, mode: mode),
      ),
    ];
  }

  List<Map<String, Object?>> _summaryRows({
    required OperationalReportSummary summary,
    required List<TripExplorerRecord> records,
    required PanoramaMode mode,
    required String selectedEntity,
    required String filtersApplied,
    required bool isDatasetComplete,
  }) {
    final unfulfilledCount = records
        .where(
          (record) => record.operational.status == TripState.noDriversAvailable,
        )
        .length;
    final manualReviewCount = records
        .where(
          (record) =>
              record.audit.hasManualSurchargeFlow ||
              (record.audit.supportStatus?.trim().isNotEmpty ?? false) ||
              (record.audit.unfulfilledReason?.trim().isNotEmpty ?? false),
        )
        .length;
    return [
      {
        'metric': 'Escopo',
        'value': '${_modeLabel(mode)} · $selectedEntity',
        'reading': filtersApplied,
      },
      {
        'metric': 'Qualidade do dataset',
        'value': isDatasetComplete ? 'Completo' : 'Incompleto',
        'reading': isDatasetComplete
            ? 'Exportação baseada no universo filtrado materializado.'
            : 'Refine os filtros antes de usar este documento para decisão final.',
      },
      {
        'metric': 'Procura operacional',
        'value': '${summary.requestedCount} pedidos',
        'reading':
            '${summary.completedCount} concluídas; '
            '${summary.cancelledCount} canceladas; ${summary.noShowCount} no-show.',
      },
      {
        'metric': 'Conversão',
        'value': _percent(summary.completionRate),
        'reading':
            'Taxa de cancelamento: ${_percent(summary.cancellationRate)}.',
      },
      {
        'metric': 'Receita bruta',
        'value': '${summary.grossTotalMinor} minor units',
        'reading':
            'Dívida total no filtro: ${summary.totalDebtMinor} minor units.',
      },
      {
        'metric': 'Operação',
        'value': '${summary.totalDistanceKm.toStringAsFixed(1)} km',
        'reading':
            'Tempo total em serviço: ${summary.totalDuration.inMinutes} min.',
      },
      {
        'metric': 'Risco operacional',
        'value': '$manualReviewCount itens',
        'reading': '$unfulfilledCount viagens sem motorista disponível.',
      },
    ];
  }

  List<Map<String, Object?>> _attentionRows({
    required OperationalReportSummary summary,
    required List<TripExplorerRecord> records,
  }) {
    final rows = <Map<String, Object?>>[];
    if (summary.totalDebtMinor > 0) {
      rows.add({
        'severity': 'Alta',
        'area': 'Cobrança',
        'indicator': '${summary.totalDebtMinor} minor units em dívida',
        'recommendation':
            'Priorizar clientes/viagens com dívida antes de expandir capacidade.',
      });
    }
    if (summary.cancellationRate >= 0.2 && summary.requestedCount >= 5) {
      rows.add({
        'severity': 'Alta',
        'area': 'Cancelamentos',
        'indicator': _percent(summary.cancellationRate),
        'recommendation':
            'Auditar motivos e janelas com maior cancelamento; comparar por motorista e período.',
      });
    }
    final noDriversCount = records
        .where(
          (record) => record.operational.status == TripState.noDriversAvailable,
        )
        .length;
    if (noDriversCount > 0) {
      rows.add({
        'severity': 'Média',
        'area': 'Oferta',
        'indicator': '$noDriversCount viagens sem motorista',
        'recommendation':
            'Cruzar com períodos e zonas de recolha para ajustar disponibilidade.',
      });
    }
    final missingMeteringCount = records
        .where((record) => !record.operational.hasMeteringData)
        .length;
    if (missingMeteringCount > 0) {
      rows.add({
        'severity': 'Média',
        'area': 'Dados',
        'indicator': '$missingMeteringCount viagens sem metering completo',
        'recommendation':
            'Confirmar tracking e estados finais antes de usar métricas de distância/tempo.',
      });
    }
    final manualSurchargeCount = records
        .where((record) => record.audit.hasManualSurchargeFlow)
        .length;
    if (manualSurchargeCount > 0) {
      rows.add({
        'severity': 'Baixa',
        'area': 'Pricing',
        'indicator': '$manualSurchargeCount ajustes manuais',
        'recommendation':
            'Rever razões para decidir se alguma regra deve passar ao tarifário.',
      });
    }
    if (rows.isEmpty) {
      rows.add({
        'severity': 'Info',
        'area': 'Operação',
        'indicator': 'Sem alertas relevantes no filtro',
        'recommendation':
            'Usar o ranking e os dados detalhados para acompanhamento de rotina.',
      });
    }
    return rows;
  }

  List<Map<String, Object?>> _topRows({
    required List<OperationalReportGroupRow> groupRows,
    required List<TripExplorerRecord> records,
    required PanoramaMode mode,
  }) {
    if (groupRows.isNotEmpty) {
      final sorted = groupRows.toList(growable: false)
        ..sort(
          (left, right) => right.summary.grossTotalMinor.compareTo(
            left.summary.grossTotalMinor,
          ),
        );
      return sorted
          .take(10)
          .map((row) {
            return {
              'rank': sorted.indexOf(row) + 1,
              'group': row.label,
              'requestedCount': row.summary.requestedCount,
              'completionRate': _percent(row.summary.completionRate),
              'cancellationRate': _percent(row.summary.cancellationRate),
              'grossTotalMinor': row.summary.grossTotalMinor,
              'totalDebtMinor': row.summary.totalDebtMinor,
              'reading': _groupReading(row),
            };
          })
          .toList(growable: false);
    }

    final sortedRecords = records.toList(growable: false)
      ..sort(
        (left, right) => (right.financial.finalCost?.amountMinor ?? 0)
            .compareTo(left.financial.finalCost?.amountMinor ?? 0),
      );
    return sortedRecords
        .take(10)
        .map((record) {
          return {
            'rank': sortedRecords.indexOf(record) + 1,
            'group': _identityPresenter.tripReference(
              record.operational.tripId,
            ),
            'requestedCount': 1,
            'completionRate': _isCompleted(record.operational.status)
                ? '100.0%'
                : '0.0%',
            'cancellationRate': _isCancelled(record.operational.status)
                ? '100.0%'
                : '0.0%',
            'grossTotalMinor': record.financial.finalCost?.amountMinor ?? 0,
            'totalDebtMinor': record.financial.totalDebt?.amountMinor ?? 0,
            'reading': _recordReading(record, mode),
          };
        })
        .toList(growable: false);
  }

  String _groupReading(OperationalReportGroupRow row) {
    if (row.summary.totalDebtMinor > 0) {
      return 'Acompanhar dívida neste grupo.';
    }
    if (row.summary.cancellationRate >= 0.2 &&
        row.summary.requestedCount >= 5) {
      return 'Cancelamento acima do esperado; abrir detalhe do grupo.';
    }
    if (row.summary.completedCount == 0 && row.summary.requestedCount > 0) {
      return 'Sem viagens concluídas no período filtrado.';
    }
    return 'Grupo operacionalmente estável no filtro atual.';
  }

  String _recordReading(TripExplorerRecord record, PanoramaMode mode) {
    final debt = record.financial.totalDebt?.amountMinor ?? 0;
    if (debt > 0) {
      return 'Dívida pendente; validar cobrança.';
    }
    if (record.audit.unfulfilledReason?.trim().isNotEmpty ?? false) {
      return 'Viagem não concretizada com motivo operacional registado.';
    }
    if (record.audit.hasManualSurchargeFlow) {
      return 'Contém ajuste manual de preço.';
    }
    return mode == PanoramaMode.detail
        ? 'Viagem relevante no detalhe filtrado.'
        : 'Registo relevante no filtro.';
  }

  bool _isCancelled(TripState status) {
    return status == TripState.cancelledByClient ||
        status == TripState.cancelledByDriver ||
        status == TripState.noShow;
  }

  bool _isCompleted(TripState status) {
    return status == TripState.completed || status == TripState.chargeApplied;
  }

  String _modeLabel(PanoramaMode mode) {
    return switch (mode) {
      PanoramaMode.detail => 'Detalhe',
      PanoramaMode.client => 'Cliente',
      PanoramaMode.driver => 'Motorista',
      PanoramaMode.vehicle => 'Viatura',
      PanoramaMode.period => 'Período',
    };
  }

  String _percent(double value) {
    return '${(value * 100).toStringAsFixed(1)}%';
  }
}

const List<ReportExportColumn> _summaryColumns = [
  ReportExportColumn(
    key: 'metric',
    label: 'Indicador',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'value',
    label: 'Valor',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'reading',
    label: 'Leitura operacional',
    type: ReportExportCellType.text,
  ),
];

const List<ReportExportColumn> _attentionColumns = [
  ReportExportColumn(
    key: 'severity',
    label: 'Prioridade',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'area',
    label: 'Área',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'indicator',
    label: 'Sinal',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'recommendation',
    label: 'Ação sugerida',
    type: ReportExportCellType.text,
  ),
];

const List<ReportExportColumn> _topColumns = [
  ReportExportColumn(
    key: 'rank',
    label: 'Rank',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'group',
    label: 'Grupo ou viagem',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'requestedCount',
    label: 'Pedidos',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'completionRate',
    label: 'Conclusão',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'cancellationRate',
    label: 'Cancelamento',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'grossTotalMinor',
    label: 'Receita bruta minor',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'totalDebtMinor',
    label: 'Dívida minor',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'reading',
    label: 'Leitura',
    type: ReportExportCellType.text,
  ),
];
