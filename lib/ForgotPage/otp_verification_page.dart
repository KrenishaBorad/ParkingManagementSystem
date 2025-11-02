import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parkinmanagementsystem/user_home.dart';
import '../Adminpenal/admin_home.dart';
class OtpVerificationPage extends StatefulWidget {
  final String email;
  final String selectedRole;
  OtpVerificationPage({required this.email, required this.selectedRole});
  @override
  _OtpVerificationPageState createState() => _OtpVerificationPageState();
}
class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;
  Future<void> verifyOtp() async {
    String enteredOtp = _otpController.text.trim();
    if (enteredOtp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please enter OTP.")));
      return;
    }
    setState(() => _isLoading = true);
    try {
      var otpRecord = await FirebaseFirestore.instance.collection('otp_requests').doc(widget.email).get();
      if (otpRecord.exists) {
        String storedOtp = otpRecord['otp'];

        if (enteredOtp == storedOtp) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("OTP verified successfully!")));
          if (widget.selectedRole == 'Admin') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => AdminPage(email: widget.email,)),
            );
          } else if (widget.selectedRole == 'Watchman') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => WatchmanHomePage(email: widget.email)),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Invalid OTP")));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("OTP expired or not found")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error verifying OTP: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("OTP Verification")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Enter the OTP sent to your email", style: TextStyle(fontSize: 18)),
            SizedBox(height: 20),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "OTP", border: OutlineInputBorder()),
            ),
            SizedBox(height: 20),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: verifyOtp,
              child: Text("Verify OTP"),
            ),
          ],
        ),
      ),
    );
  }
}
