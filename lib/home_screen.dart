import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' hide TextSpan;
// import 'package:flutter/services.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf_csv/pdf.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'excel_extraction.dart';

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
  late TextEditingController organization;
  late TextEditingController voucherNo;
  late TextEditingController voucherDate;
  late TextEditingController address;
  late TextEditingController phone;
  late TextEditingController gstNo;
  late TextEditingController partyName;
  late TextEditingController partyAddr;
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
    // final templ = templateFile;
    // final template = await templ!.readAsString();
    // final template = await rootBundle.loadString('assets/example/template.yaml');
    // MANUAL FORM DATA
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
    final finalData = await convertXlsxToJson(formData);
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
      body: Column(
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
    );
  }
}
