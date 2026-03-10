# ADR 0029: Native Report CSV Share via Injected Service

## Status
- Accepted

## Contexto
- O backoffice precisava de trocar a exportação CSV em `Relatórios` de um preview/cópia manual para a share sheet nativa em Android/iOS.
- O CSV já era gerado pelo pipeline de reports no repositório e não devia ser duplicado noutra serialização.
- A integração com APIs de plataforma (`share_plus`, `path_provider`, ficheiros temporários) não podia contaminar Presentation nem Domain.
- O comportamento fora de mobile precisava de continuar funcional, com fallback para preview/cópia.

## Decisão
- Introduzir `ReportCsvShareService` como contrato puro Dart em Domain, injetado via Riverpod.
- Manter `ReportsRepository.exportReportCsv(...)` e `ExportReportsCsv` como source of truth do conteúdo CSV.
- Implementar a partilha em Data:
  - Android/iOS: gravar CSV temporário com BOM UTF-8 e abrir `Share.shareXFiles(...)`;
  - web/desktop: devolver `fallbackRequired` sem tentar file-share.
- Modelar o resultado da partilha com `ReportCsvShareOutcome`:
  - `shared`
  - `sharedUnknown`
  - `dismissed`
  - `fallbackRequired`
  - `failed`
- Passar a âncora de iPad/macOS via value object puro Dart `ShareAnchorBounds`, convertido para `Rect` apenas em Data.
- Reter exportações temporárias recentes num diretório dedicado (`reports_exports`) com pruning oportunístico:
  - remover ficheiros com mais de 7 dias;
  - manter no máximo os 5 mais recentes;
  - não apagar agressivamente o ficheiro imediatamente após o share regressar.
- Em Presentation:
  - `ReportsExportController` gera CSV e tenta partilha nativa;
  - o diálogo de preview/cópia abre apenas quando o outcome for `fallbackRequired`.

## Consequências
- Positivas:
  - UX nativa em mobile, com acesso a Ficheiros, email, Drive, WhatsApp e apps equivalentes.
  - Clean Architecture preservada: plataforma e file IO ficam encapsulados em Data.
  - um único source of truth para o conteúdo CSV.
- Trade-offs:
  - o fluxo de exportação passa a depender de um serviço adicional injetado.
  - a retenção temporária exige pruning local para evitar acumulação de ficheiros.
  - web/desktop mantêm um comportamento diferente do mobile por limitação de file-share nativo adotada nesta fase.

## Implementação associada
- Domain:
  - `report_csv_share_service.dart`
  - `report_csv_share_outcome.dart`
  - `share_anchor_bounds.dart`
- Data:
  - `report_csv_share_service_io.dart`
  - `report_csv_share_service_stub.dart`
  - `report_csv_share_service_provider.dart`
- Presentation:
  - `reports_export_controller.dart`
  - `admin_reports_screen.dart`
