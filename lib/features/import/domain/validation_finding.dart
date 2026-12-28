enum FindingSeverity { error, warning }

enum FindingCode {
  // Errors
  e001(FindingSeverity.error, 'E-001', 'Schema line missing'),
  e002(FindingSeverity.error, 'E-002', 'Unsupported schema'),
  e003(FindingSeverity.error, 'E-003', 'Comment after header'),
  e004(FindingSeverity.error, 'E-004', 'pack_id invalid'),
  e005(FindingSeverity.error, 'E-005', 'title invalid'),
  e006(FindingSeverity.error, 'E-006', 'version invalid'),
  e007(FindingSeverity.error, 'E-007', 'language invalid'),
  e008(FindingSeverity.error, 'E-008', 'Header row missing/empty file'),
  e010(FindingSeverity.error, 'E-010', 'Required column missing'),
  e011(FindingSeverity.error, 'E-011', 'Duplicate id'),
  e012(FindingSeverity.error, 'E-012', 'Invalid id chars'),
  e013(FindingSeverity.error, 'E-013', 'Empty question'),
  e014(FindingSeverity.error, 'E-014', 'Non-contiguous options'),
  e015(FindingSeverity.error, 'E-015', 'Fewer than 2 options'),
  e016(FindingSeverity.error, 'E-016', 'Correct references unknown option'),
  e017(FindingSeverity.error, 'E-017', 'Wrong number of correct answers'),
  e018(FindingSeverity.error, 'E-018', 'Multi with zero/all correct'),
  e019(FindingSeverity.error, 'E-019', 'Malformed media reference'),
  e020(FindingSeverity.error, 'E-020', 'Malformed CSV row'),
  e021(FindingSeverity.error, 'E-021', 'File exceeds limits'),
  e022(FindingSeverity.error, 'E-022', 'Unreadable file/encoding'),

  e023(
    FindingSeverity.error,
    'E-023',
    'The zip must contain exactly one CSV file',
  ),

  // Warnings
  w001(FindingSeverity.warning, 'W-001', 'Semicolon delimiter assumed'),
  w002(FindingSeverity.warning, 'W-002', 'Unknown metadata key'),
  w003(FindingSeverity.warning, 'W-003', 'Unknown column'),
  w101(FindingSeverity.warning, 'W-101', 'Type defaulted to single'),
  w102(FindingSeverity.warning, 'W-102', 'Difficulty coerced'),
  w103(FindingSeverity.warning, 'W-103', 'Excess tags dropped'),
  w104(FindingSeverity.warning, 'W-104', 'Options ignored for truefalse'),
  w105(FindingSeverity.warning, 'W-105', 'Missing explanation'),
  w106(FindingSeverity.warning, 'W-106', 'Picture or video not found'),
  w107(FindingSeverity.warning, 'W-107', 'Audio is not supported'),
  w108(FindingSeverity.warning, 'W-108', 'Picture or video left out'),
  w109(FindingSeverity.warning, 'W-109', 'Web addresses are not downloaded'),
  w210(
    FindingSeverity.warning,
    'W-210',
    'Conflicting chapter intro data on subsequent rows',
  ),
  w211(
    FindingSeverity.warning,
    'W-211',
    'overview metadata present in qe-csv/1 (ignored)',
  );

  final FindingSeverity severity;
  final String code;
  final String message;

  const FindingCode(this.severity, this.code, this.message);
}

class ValidationFinding {
  final FindingCode code;
  final int? rowNumber;
  final String? columnName;
  final String? offendingValue;
  final String customMessage;

  const ValidationFinding({
    required this.code,
    this.rowNumber,
    this.columnName,
    this.offendingValue,
    this.customMessage = '',
  });

  bool get isError => code.severity == FindingSeverity.error;
  bool get isWarning => code.severity == FindingSeverity.warning;

  @override
  String toString() {
    final buf = StringBuffer('[${code.code}] ${code.message}');
    if (customMessage.isNotEmpty) buf.write(': $customMessage');
    if (rowNumber != null) buf.write(' (Row $rowNumber)');
    if (columnName != null) buf.write(' [Col: $columnName]');
    if (offendingValue != null) buf.write(' -> "$offendingValue"');
    return buf.toString();
  }
}
