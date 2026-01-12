import 'dart:io';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

Future<Map<String, dynamic>> convertXlsxToJson(Map<String, dynamic> formData) async {
  final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['xls', 'xlsx']);

  if (result == null) {
    throw Exception("No XLS selected");
  }

  final bytes = await File(result.files.single.path!).readAsBytes();
  final excel = Excel.decodeBytes(bytes);

  // final items = extractItems(excel);
  final data = extractItems(excel);
  final items = data['items'];
  final num totalQty = data['totalQty'];
  final num totalTaxable = data['totalTaxable'];
  final num totalTaxAmount = data['totalTaxAmount'];
  final num totalNetAmount = data['totalNetAmount'];

  return {
    ...formData,
    "items": items,
    "totalAssetValue": totalTaxable.toStringAsFixed(2),
    "totalQty": totalQty.toStringAsFixed(2),
    "totalGst": totalTaxAmount.toStringAsFixed(2),
    "total": totalNetAmount.toStringAsFixed(2),
  };
}

Data? getCell(List<Data?> row, int index) {
  return index < row.length ? row[index] : null;
}

int? cellInt(Data? cell) {
  if (cell == null || cell.value == null) return null;

  final CellValue v = cell.value!;

  if (v is IntCellValue) return v.value;
  if (v is DoubleCellValue) return v.value.toInt();
  if (v is TextCellValue) return int.tryParse(v.value.text!.trim());

  return null;
}

String cellText(Data? cell) {
  if (cell == null || cell.value == null) return '';

  final CellValue v = cell.value!;

  if (v is TextCellValue) return v.value.text!.trim();
  if (v is IntCellValue) return v.value.toString();
  if (v is DoubleCellValue) return v.value.toString();

  return '';
}

double cellDouble(Data? cell) {
  if (cell == null || cell.value == null) return 0.0;

  final CellValue v = cell.value!;

  if (v is DoubleCellValue) return v.value;
  if (v is IntCellValue) return v.value.toDouble();
  if (v is TextCellValue) {
    return double.tryParse(v.value.text!.trim()) ?? 0.0;
  }

  return 0.0;
}

Map<String, dynamic> extractItems(Excel excel) {
  final sheet = excel.tables.values.first;
  final rows = sheet.rows;

  final List<Map<String, dynamic>> items = [];

  double totalQty = 0;
  double totalNetAmount = 0;
  double totalTaxable = 0;
  double totalTaxAmount = 0;

  bool itemStarted = false;
  int expectedSerial = 1;

  for (final row in rows) {
    final serial = cellInt(getCell(row, 0));

    // Start items table
    if (!itemStarted && serial == 1) {
      itemStarted = true;
      expectedSerial = 1;
    }

    if (!itemStarted) continue;

    // Stop when serial breaks
    if (serial != expectedSerial) break;

    final qty = cellDouble(getCell(row, 3));
    final taxable = cellDouble(getCell(row, 5));
    final taxAmount = cellDouble(getCell(row, 8));
    final netAmount = cellDouble(getCell(row, 9));

    totalQty += qty;
    totalTaxable += taxable;
    totalTaxAmount += taxAmount;
    totalNetAmount += netAmount;

    items.add({
      "name": cellText(getCell(row, 1)),
      "hsnCode": cellText(getCell(row, 2)),
      "qty": qty,
      "rate": cellDouble(getCell(row, 4)),
      "taxableValue": taxable,
      "discount": cellText(getCell(row, 6)),
      "taxRatio": cellDouble(getCell(row, 7)),
      "taxAmount": taxAmount,
      "netAmount": netAmount,
    });

    expectedSerial++;
  }

  return {
    "items": items,
    "totalQty": totalQty,
    "totalTaxable": totalTaxable,
    "totalTaxAmount": totalTaxAmount,
    "totalNetAmount": totalNetAmount,
    // "roundOff": _roundOff(totalNetAmount),
    // "gstTable": _buildGstTable(items),
  };
}
