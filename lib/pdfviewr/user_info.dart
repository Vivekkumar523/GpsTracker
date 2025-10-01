import 'package:flutter/material.dart';
import 'package:trackerapp/pdfviewr/pdf_screen.dart';

class FormPage extends StatefulWidget {
  @override
  _FormPageState createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController fNameCtrl = TextEditingController();
  final TextEditingController mNameCtrl = TextEditingController();
  final TextEditingController lNameCtrl = TextEditingController();
  final TextEditingController ageCtrl = TextEditingController();
  final TextEditingController mobileCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("User Form")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                  controller: fNameCtrl,
                  decoration: InputDecoration(labelText: "First Name")),
              TextFormField(
                  controller: mNameCtrl,
                  decoration: InputDecoration(labelText: "Middle Name")),
              TextFormField(
                  controller: lNameCtrl,
                  decoration: InputDecoration(labelText: "Last Name")),
              TextFormField(
                  controller: ageCtrl,
                  decoration: InputDecoration(labelText: "Age"),
                  keyboardType: TextInputType.number),
              TextFormField(
                  controller: mobileCtrl,
                  decoration: InputDecoration(labelText: "Mobile No"),
                  keyboardType: TextInputType.phone),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (context) => PdfPreviewPage(
                    //       fName: fNameCtrl.text,
                    //       mName: mNameCtrl.text,
                    //       lName: lNameCtrl.text,
                    //       age: ageCtrl.text,
                    //       mobile: mobileCtrl.text,
                    //     ),
                    //   ),
                    // );
                  }
                },
                child: Text("Generate PDF"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
