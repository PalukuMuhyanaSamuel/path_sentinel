import 'package:equatable/equatable.dart';

class DbInfo extends Equatable {
  final String path;
  final int signatureCount;
  final DateTime? lastSync;

  const DbInfo({this.path = "", this.signatureCount = 0, this.lastSync});

  @override
  List<Object?> get props => [path, signatureCount, lastSync];
}