import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InsurancePage extends StatefulWidget {
  final String patientId;
  final bool isDoctor;

  const InsurancePage({super.key, required this.patientId, required this.isDoctor});

  @override
  _InsurancePageState createState() => _InsurancePageState();
}

class _InsurancePageState extends State<InsurancePage> {
  final TextEditingController insuranceProviderController = TextEditingController();
  final TextEditingController policyNumberController = TextEditingController();
  final TextEditingController medicalConditionController = TextEditingController();
  String? uploadedDocumentUrl;
  String? certificationDocumentUrl;
  bool isUploading = false;

  Future<void> uploadDocument(bool isCertification) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() => isUploading = true);
      String fileName = result.files.single.name;
      Reference storageRef = FirebaseStorage.instance.ref().child('insurance_docs/${widget.patientId}_$fileName');
      UploadTask uploadTask = storageRef.putData(result.files.single.bytes!);
      try {
        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();
        setState(() {
          if (isCertification) {
            certificationDocumentUrl = downloadUrl;
          } else {
            uploadedDocumentUrl = downloadUrl;
          }
          isUploading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Document Uploaded Successfully!")));
      } catch (e) {
        setState(() => isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload Failed: $e")));
      }
    }
  }

  Future<void> submitPatientDetails() async {
    if (insuranceProviderController.text.isEmpty || policyNumberController.text.isEmpty || uploadedDocumentUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("All fields are required!")));
      return;
    }
    await FirebaseFirestore.instance.collection('insurance_records').doc(widget.patientId).set({
      'insurance_provider': insuranceProviderController.text,
      'policy_number': policyNumberController.text,
      'document_url': uploadedDocumentUrl,
      'status': 'Pending Doctor Review',
      'timestamp': FieldValue.serverTimestamp(),
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Details submitted! Awaiting doctor review.")));
    Navigator.pop(context);
  }

  Future<void> approveInsuranceByDoctor() async {
    if (medicalConditionController.text.isEmpty || certificationDocumentUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("All fields are required!")));
      return;
    }
    await FirebaseFirestore.instance.collection('insurance_records').doc(widget.patientId).update({'status': 'Certified'});
    await FirebaseFirestore.instance.collection('insurance_records').doc(widget.patientId).collection('doctor_approval').doc('approval').set({
      'medical_condition': medicalConditionController.text,
      'certification_document': certificationDocumentUrl,
      'approved_by': FirebaseAuth.instance.currentUser?.uid ?? 'Unknown Doctor',
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Insurance Certification Issued!")));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isDoctor ? "Doctor Verification" : "Insurance Application")),
      body: Center(
        child: Card(
          margin: EdgeInsets.all(16),
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!widget.isDoctor) ...[
                  Text("Insurance Provider", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  TextField(controller: insuranceProviderController, decoration: InputDecoration(hintText: "Enter provider name")),
                  SizedBox(height: 10),
                  Text("Policy Number", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  TextField(controller: policyNumberController, decoration: InputDecoration(hintText: "Enter policy number")),
                ] else ...[
                  Text("Medical Condition", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  TextField(controller: medicalConditionController, decoration: InputDecoration(hintText: "Enter patient medical details")),
                ],
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isUploading ? null : () => uploadDocument(widget.isDoctor),
                  child: Text(isUploading ? "Uploading..." : widget.isDoctor ? "Upload Certification Document" : "Upload Insurance Document"),
                ),
                if ((widget.isDoctor && certificationDocumentUrl != null) || (!widget.isDoctor && uploadedDocumentUrl != null))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text("Document Uploaded Successfully", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: widget.isDoctor ? approveInsuranceByDoctor : submitPatientDetails,
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: Text(widget.isDoctor ? "Approve & Certify" : "Submit Details", style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
