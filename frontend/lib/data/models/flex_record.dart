import 'package:equatable/equatable.dart';
import 'evidence.dart';

class FlexRecord extends Equatable {
  final String recordId;
  final String reportTestId;
  final String fuel;
  final num? pressureMmhg;
  final num? initialDiameterMm;
  final num? burningRateConstantMm2s;
  final String testEndRaw;
  final String sourceReportUrl;
  final int pdfPage;
  final Json raw;

  const FlexRecord({
    required this.recordId,
    required this.reportTestId,
    required this.fuel,
    this.pressureMmhg,
    this.initialDiameterMm,
    this.burningRateConstantMm2s,
    required this.testEndRaw,
    required this.sourceReportUrl,
    required this.pdfPage,
    required this.raw,
  });

  factory FlexRecord.fromJson(Json json) => FlexRecord(
    recordId: (json['record_id'] ?? '') as String,
    reportTestId: (json['report_test_id'] ?? '') as String,
    fuel: (json['fuel'] ?? '') as String,
    pressureMmhg: json['pressure_mmhg'] as num?,
    initialDiameterMm: json['initial_diameter_mm'] as num?,
    burningRateConstantMm2s: json['burning_rate_constant_mm2_s'] as num?,
    testEndRaw: (json['test_end_raw'] ?? '') as String,
    sourceReportUrl: (json['source_report_url'] ?? '') as String,
    pdfPage: (json['pdf_page'] as int?) ?? 1,
    raw: json,
  );

  @override
  List<Object?> get props => [
    recordId,
    reportTestId,
    fuel,
    pressureMmhg,
    initialDiameterMm,
    burningRateConstantMm2s,
    testEndRaw,
    sourceReportUrl,
    pdfPage,
  ];
}

