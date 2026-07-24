import 'validation_finding.dart';

class PackValidator {
  final List<ValidationFinding> _findings = [];

  List<ValidationFinding> get findings => _findings;

  void addError(
    FindingCode code, {
    int? row,
    String? col,
    String? value,
    String custom = '',
  }) {
    _findings.add(
      ValidationFinding(
        code: code,
        rowNumber: row,
        columnName: col,
        offendingValue: value,
        customMessage: custom,
      ),
    );
  }

  void addWarning(
    FindingCode code, {
    int? row,
    String? col,
    String? value,
    String custom = '',
  }) {
    _findings.add(
      ValidationFinding(
        code: code,
        rowNumber: row,
        columnName: col,
        offendingValue: value,
        customMessage: custom,
      ),
    );
  }

  bool get hasErrors => _findings.any((f) => f.isError);
}
