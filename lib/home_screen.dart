import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' hide TextSpan;
import 'package:flutter/services.dart' show FilteringTextInputFormatter, rootBundle;
import 'package:pdf_csv/excel_extraction.dart';
import 'package:pdf_csv/pdf.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FocusNode organizationNode = FocusNode();
  FocusNode invoiceNoNode = FocusNode();
  FocusNode invoiceDateNode = FocusNode();
  FocusNode addressNode = FocusNode();
  FocusNode phoneNode = FocusNode();
  FocusNode gstNoNode = FocusNode();
  FocusNode partyNameNode = FocusNode();
  FocusNode partyAddrNode = FocusNode();
  FocusNode table1Start = FocusNode();
  FocusNode table2Start = FocusNode();
  late TextEditingController organization;
  late TextEditingController voucherNo;
  late TextEditingController voucherDate;
  late TextEditingController address;
  late TextEditingController phone;
  late TextEditingController gstNo;
  late TextEditingController partyName;
  late TextEditingController partyAddr;
  late TextEditingController table1StartRow;
  late TextEditingController table2StartRow;
  File? templateFile;
  File? dataFile;

  @override
  void initState() {
    super.initState();
    organization = TextEditingController();
    voucherNo = TextEditingController();
    voucherDate = TextEditingController();
    address = TextEditingController();
    phone = TextEditingController();
    gstNo = TextEditingController();
    partyName = TextEditingController();
    partyAddr = TextEditingController();
    table1StartRow = TextEditingController();
    table2StartRow = TextEditingController();

    _getValues();
  }

  void _getValues() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    organization.text = prefs.getString("organization") ?? "";
    voucherNo.text = prefs.getString("voucherNo") ?? "";
    voucherDate.text = prefs.getString("voucherDate") ?? "";
    address.text = prefs.getString("address") ?? "";
    phone.text = prefs.getString("phone") ?? "";
    gstNo.text = prefs.getString("gstNo") ?? "";
    partyName.text = prefs.getString("partyName") ?? "";
    partyAddr.text = prefs.getString("partyAddr") ?? "";
    table1StartRow.text = prefs.getString("table1StartRow") ?? "";
    table2StartRow.text = prefs.getString("table2StartRow") ?? "";
  }

  void setValues(String key, String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  // _selectTemplate() async {
  //   FilePickerResult? result = await FilePicker.platform.pickFiles(
  //     dialogTitle: "Select Template",
  //     type: FileType.custom,
  //     allowedExtensions: ['yaml', 'yml'],
  //   );
  //   if (result != null) {
  //     setState(() {
  //       templateFile = File(result.files.single.path!);
  //     });
  //   }
  // }

  void _print() async {
    final template = await rootBundle.loadString('assets/example/template.yaml');
    final formData = {
      "organization": organization.text,
      "voucherType": "Sale",
      "saleBillHintText": "ORIGINAL COPY",
      "shippingCharge": "0.00",
      "branchAddress": address.text,
      "branchGstNo": gstNo.text,
      "branchPhone": phone.text,
      "voucherNo": voucherNo.text,
      "voucherDate": voucherDate.text,
      "partyName": partyName.text,
      "partyAddress": partyAddr.text,
    };
    int table1 = int.parse(table1StartRow.text);
    int table2 = int.parse(table2StartRow.text);
    final finalData = await convertXlsxToJson(formData, table1, table2);
    final pdf = await generatePdf(template, jsonEncode(finalData));
    await savePdf(pdf, "report.pdf");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 15,
        backgroundColor: const Color.fromARGB(255, 239, 243, 176),
        title: Text(
          "PDF CSV",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    width: 150,
                    child: Text(
                      'Organization',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 400,
                    height: 40,
                    child: TextFormField(
                      focusNode: organizationNode,
                      autofocus: true,
                      controller: organization,
                      onFieldSubmitted: (value) {
                        setValues("organization", value);
                      },
                      decoration: InputDecoration(border: OutlineInputBorder()),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    width: 150,
                    child: Text(
                      'Address',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 400,
                    height: 40,
                    child: TextFormField(
                      focusNode: addressNode,
                      autofocus: true,
                      controller: address,
                      onFieldSubmitted: (value) {
                        setValues("address", value);
                      },
                      decoration: InputDecoration(border: OutlineInputBorder()),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    width: 150,
                    child: Text(
                      'Phone',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 400,
                    height: 40,
                    child: TextFormField(
                      focusNode: phoneNode,
                      autofocus: true,
                      controller: phone,
                      onFieldSubmitted: (value) {
                        setValues("phone", value);
                      },
                      decoration: InputDecoration(border: OutlineInputBorder()),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    width: 150,
                    child: Text(
                      'GSTIN',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 400,
                    height: 40,
                    child: TextFormField(
                      focusNode: gstNoNode,
                      autofocus: true,
                      controller: gstNo,
                      onFieldSubmitted: (value) {
                        setValues("gstNo", value);
                      },
                      decoration: InputDecoration(border: OutlineInputBorder()),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    width: 150,
                    child: Text(
                      'Party Name',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 400,
                    height: 40,
                    child: TextFormField(
                      focusNode: partyNameNode,
                      autofocus: true,
                      controller: partyName,
                      onFieldSubmitted: (value) {
                        setValues("partyName", value);
                      },
                      decoration: InputDecoration(border: OutlineInputBorder()),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    width: 150,
                    child: Text(
                      'Party Address',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 400,
                    height: 40,
                    child: TextFormField(
                      focusNode: partyAddrNode,
                      autofocus: true,
                      controller: partyAddr,
                      onFieldSubmitted: (value) {
                        setValues("partyAddr", value);
                      },
                      decoration: InputDecoration(border: OutlineInputBorder()),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    width: 150,
                    child: Text(
                      'Invoice no',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    height: 40,
                    child: TextFormField(
                      focusNode: invoiceNoNode,
                      controller: voucherNo,
                      onFieldSubmitted: (value) {
                        setValues("voucherNo", value);
                      },
                      decoration: InputDecoration(border: OutlineInputBorder()),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    width: 150,
                    child: Text(
                      'Invoice Date',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    height: 40,
                    child: TextFormField(
                      focusNode: invoiceDateNode,
                      onFieldSubmitted: (value) {
                        setValues("voucherDate", value);
                      },
                      controller: voucherDate,
                      decoration: InputDecoration(border: OutlineInputBorder()),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                    width: 150,
                    child: Text(
                      'Items start row',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    height: 40,
                    child: TextFormField(
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      focusNode: table1Start,
                      onFieldSubmitted: (value) {
                        setValues("table1StartRow", value.toString());
                      },
                      controller: table1StartRow,
                      decoration: InputDecoration(border: OutlineInputBorder(), hintText: "Number only"),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 60,
                    width: 150,
                    child: Text(
                      'Tax Summary start row',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    height: 40,
                    child: TextFormField(
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      focusNode: table2Start,
                      onFieldSubmitted: (value) {
                        setValues("table2StartRow", value.toString());
                      },
                      controller: table2StartRow,
                      decoration: InputDecoration(border: OutlineInputBorder(), hintText: "Number only"),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 15,
                children: [
                  Text(
                    templateFile?.path ?? "Select a Data File",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  // ElevatedButton(
                  //   onPressed: _selectTemplate,
                  //   style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 114, 155, 231)),
                  //   child: Text(
                  //     "Select",
                  //     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                  //   ),
                  // ),
                  ElevatedButton(
                    onPressed: _print,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 189, 228, 144)),
                    child: Text(
                      "Print",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
