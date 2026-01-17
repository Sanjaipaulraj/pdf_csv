import 'dart:io';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

Future<Map<String, dynamic>> convertXlsxToJson(Map<String, dynamic> formData, int table1, int table2) async {
  final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['xls', 'xlsx']);

  if (result == null) {
    throw Exception("No XLS selected");
  }

  final bytes = await File(result.files.single.path!).readAsBytes();
  final excel = Excel.decodeBytes(bytes);

  final data = extractItemsWithStartRows(excel, table1, table2);
  final items = data['items'];
  final num totalQty = data['totalQty'];
  final num totalTaxable = data['totalTaxable'];
  final num totalTaxAmount = data['totalTaxAmount'];
  final num totalNetAmount = data['totalNetAmount'];
  final taxSummary = data['gstTable'];

  // print(taxSummary);

  return {
    ...formData,
    "totalAssetValue": totalTaxable.toStringAsFixed(2),
    "totalQty": totalQty.toStringAsFixed(2),
    "totalGst": totalTaxAmount.toStringAsFixed(2),
    "total": totalNetAmount.toStringAsFixed(2),
    "items": items,
    "taxSummary": taxSummary,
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

double _roundOff(double amount) {
  final rounded = amount.roundToDouble();
  return double.parse((rounded - amount).toStringAsFixed(2));
}

Map<String, dynamic> extractItemsWithStartRows(Excel excel, int table1StartRow, int table2StartRow) {
  final sheet = excel.tables.values.first;
  final rows = sheet.rows;

  final List<Map<String, dynamic>> items = [];

  double totalQty = 0;
  double totalNetAmount = 0;
  double totalTaxable = 0;
  double totalTaxAmount = 0;

  int expectedSerial = 1;
  int expectSerial = 1;

  for (int r = table1StartRow; r < rows.length; r++) {
    final row = rows[r];

    final serial = cellInt(getCell(row, 0));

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

  final List<Map<String, dynamic>> gstTable = [];

  for (int r = table2StartRow; r < rows.length; r++) {
    final row = rows[r];

    final serial = cellInt(getCell(row, 0));

    // Stop when serial breaks
    if (serial != expectSerial) break;

    // // Stop on empty row
    // final isEmpty = row.every((cell) => cell == null || cell.value == null || cell.value.toString().isEmpty);
    // if (isEmpty) break;

    gstTable.add({
      "ratio": cellDouble(getCell(row, 1)),
      "assetValue": cellDouble(getCell(row, 2)),
      "cgst": cellDouble(getCell(row, 3)),
      "sgst": cellDouble(getCell(row, 4)),
      "igst": cellDouble(getCell(row, 5)),
      "cess": cellDouble(getCell(row, 6)),
      "total": cellDouble(getCell(row, 7)),
    });
  }

  return {
    "items": items,
    "totalQty": totalQty,
    "totalTaxable": totalTaxable,
    "totalTaxAmount": totalTaxAmount,
    "totalNetAmount": totalNetAmount,
    "roundOff": _roundOff(totalNetAmount),
    "gstTable": gstTable,
  };
}
