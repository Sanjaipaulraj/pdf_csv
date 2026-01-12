import 'dart:convert';
import 'dart:io';
import 'package:dart_pdf/dart_pdf.dart';
import 'package:flutter/services.dart';
// import 'package:path_provider/path_provider.dart'; //----> if we use system folders for save

Future<void> loadPdfFonts() async {
  final fontPath = 'assets/fonts';
  final courierRegular = await rootBundle.loadStructuredBinaryData<ByteData>(
    '$fontPath/CourierPrime-Regular.ttf',
    (data) => data,
  );

  final courierBold = await rootBundle.loadStructuredBinaryData<ByteData>(
    '$fontPath/CourierPrime-Bold.ttf',
    (data) => data,
  );
  final arialRegular = await rootBundle.loadStructuredBinaryData<ByteData>(
    '$fontPath/Arial-Regular.ttf',
    (data) => data,
  );
  final arialBold = await rootBundle.loadStructuredBinaryData<ByteData>('$fontPath/Arial-Bold.ttf', (data) => data);
  final notoSansRegular = await rootBundle.loadStructuredBinaryData<ByteData>(
    '$fontPath/NotoSansTamil.ttf',
    (data) => data,
  );
  PdfContext.instance.addFont('CourierPrime', 'Regular', courierRegular);
  PdfContext.instance.addFont('CourierPrime', 'Bold', courierBold);
  PdfContext.instance.addFont('NotoSans', 'Regular', notoSansRegular);
  PdfContext.instance.addFont('Arial', 'Regular', arialRegular);
  PdfContext.instance.addFont('Arial', 'Bold', arialBold);
}

Future<Uint8List> generatePdf(String template, String data) {
  return Document.fromYaml(template).save(PdfContext.instance, jsonDecode(data));
}

Future<Directory> getProjectDirectory() async {
  return Directory(Directory.current.path); // current Project folder path
}

Future<File> savePdf(Uint8List bytes, String filename) async {
  // final directory = await getApplicationDocumentsDirectory(); ---> System Document folder path
  final directory = await getProjectDirectory();
  final file = File('${directory.path}/$filename');

  await file.writeAsBytes(bytes);
  return file;
}
