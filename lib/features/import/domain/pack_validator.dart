import 'validation_finding.dart';

class PackValidator {
  final List<ValidationFinding> _findings = [];

  List<ValidationFinding> get findings => _findings;

  /// Kept while adding: the parser asks after every row, and searching all
  /// findings each time made a long file with many warnings crawl (C-32).
  bool hasErrors = false;

  void addError(
    FindingCode code, {
    int? row,
    String? col,
    String? value,
    String custom = '',
  }) {
    hasErrors = true;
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
}
