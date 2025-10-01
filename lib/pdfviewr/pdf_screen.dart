// import 'package:flutter/material.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';

// class PdfPreviewPage extends StatelessWidget {
//   final String fName, mName, lName, age, mobile;

//   PdfPreviewPage({
//     required this.fName,
//     required this.mName,
//     required this.lName,
//     required this.age,
//     required this.mobile,
//   });

//   Future<pw.Document> _generatePdf() async {
//     final pdf = pw.Document();

//     pdf.addPage(
//       pw.Page(
//         pageFormat: PdfPageFormat.a4,
//         clip: false,
//         margin: pw.EdgeInsets.all(32),
//         build: (pw.Context context) {
//           return pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               pw.Text("Bank Application Form",
//                   style: pw.TextStyle(
//                       fontSize: 24, fontWeight: pw.FontWeight.bold)),
//               pw.SizedBox(height: 20),

//               // Row for Name
//               pw.Row(
//                 children: [
//                   buildField("First Name", fName),
//                   pw.SizedBox(width: 10),
//                   buildField("Middle Name", mName),
//                   pw.SizedBox(width: 10),
//                   buildField("Last Name", lName),
//                 ],
//               ),

//               pw.SizedBox(height: 20),
//               // Row for Age and Mobile
//               pw.Row(
//                 children: [
//                   buildField("Age", age, width: 100),
//                   pw.SizedBox(width: 20),
//                   buildField("Mobile No", mobile, width: 150),
//                 ],
//               ),

//               pw.SizedBox(height: 40),
//               pw.Text(
//                 "Signature: ____________________________",
//                 style: pw.TextStyle(fontSize: 14),
//               ),
//             ],
//           );
//         },
//       ),
//     );

//     return pdf;
//   }

//   pw.Widget buildField(String label, String value, {double width = 120}) {
//     return pw.Column(
//         crossAxisAlignment: pw.CrossAxisAlignment.start,
//         children: [
//           pw.Text(label, style: pw.TextStyle(fontSize: 10)),
//           pw.SizedBox(height: 10),
//           pw.Container(
//             width: width,
//             padding: pw.EdgeInsets.all(5),
//             decoration: pw.BoxDecoration(
//               border: pw.Border.all(color: PdfColors.black),
//             ),
//             child: pw.Text(value, style: pw.TextStyle(fontSize: 12)),
//           )
//         ]);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("PDF Preview")),
//       body: PdfPreview(
//         build: (format) async => (await _generatePdf()).save(),
//         actions: [], // remove default share/print/save buttons
//         canChangePageFormat: false, // disables page format button
//         allowPrinting: false, // disables print option
//         allowSharing: false, // disables share option
//         canDebug: false,
//       ),
//     );
//   }
// }
