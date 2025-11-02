import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';

Future<void> sendOtpToEmail(String email, String otp, String name) async {
  String username = 'krenipatel005@gmail.com'; // ⚡ Your Gmail
  String password = "cydgxrgawjumryen"; // ⚡ Your Gmail App Password

  final smtpServer = gmail(username, password);

  final message = Message()
    ..from = Address(username, 'Parking Management')
    ..recipients.add(email) // ⚡ Send to user's email
    ..subject = 'Your OTP Code'
    ..text = 'Hello $name,\n\nYour OTP code is: $otp\n\nThank you for using our ParkEase Application';

  try {
    await send(message, smtpServer);
    print('OTP Email sent successfully to $email');
  } on MailerException catch (e) {
    print('Failed to send OTP email: $e');
    throw Exception('Failed to send OTP email.');
  }
}
