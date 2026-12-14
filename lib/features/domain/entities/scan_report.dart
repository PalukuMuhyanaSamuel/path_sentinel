import 'package:equatable/equatable.dart';

class ScanReport extends Equatable {
  final String id;
  final String path;
  final DateTime date;
  final String? software;
  final String? severity;
  final String? cve;
  final String? description;
  final String? remediation;

  const ScanReport({
    this.id = '',
    required this.path,
    required this.date,
    this.software,
    this.severity,
    this.cve,
    this.description,
    this.remediation,
  });

  bool get isVulnerable => severity != null;

  @override
  List<Object?> get props => [id, path, date];
}