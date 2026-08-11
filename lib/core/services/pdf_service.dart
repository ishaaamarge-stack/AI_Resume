import 'dart:io';
import 'dart:ui' show Rect;
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../constants/app_constants.dart';

class SelectedResume {
  final String name, path;
  final int size;
  final String text;
  const SelectedResume({
    required this.name,
    required this.path,
    required this.size,
    required this.text,
  });
}

class PdfService {
  static const sampleText = '''
Jordan Lee
Fictional Test Candidate
jordan.lee@example.com | +1 555 010 2468
San Francisco, CA | linkedin.com/in/jordanlee-demo | github.com/jordanlee-demo

PROFESSIONAL SUMMARY
Flutter developer with 3 years of experience building responsive mobile applications. Skilled in Dart, Flutter, Firebase, REST APIs, automated testing, Git, and agile collaboration.

EXPERIENCE
Mobile Application Developer | Northstar Labs | 2023 - Present
- Developed and maintained three Flutter applications used by more than 10,000 monthly users.
- Reduced initial screen load time by 28% through image caching and state-management improvements.
- Integrated REST APIs, Firebase Authentication, Cloud Firestore, and crash reporting.
- Collaborated with designers and backend engineers during two-week agile sprints.

Junior Flutter Developer | Bright Pixel Studio | 2021 - 2023
- Built reusable Flutter widgets for Android and iOS applications.
- Added unit and widget tests that increased critical-flow test coverage from 45% to 78%.
- Resolved accessibility and responsive-layout issues across phone and tablet sizes.

PROJECTS
JobTrack - Job Application Manager
- Created a Flutter application for tracking applications, interviews, and follow-up tasks.
- Implemented offline storage, search, filters, and scheduled reminders.

Expense Lens - Personal Finance Dashboard
- Developed charts and category-based spending insights using Flutter and Firebase.
- Improved dashboard rendering time by 20% after profiling expensive widget rebuilds.

SKILLS
Dart, Flutter, Firebase, REST APIs, Git, SQL, JavaScript, Provider, Riverpod, Unit Testing, Widget Testing, CI/CD, Agile

EDUCATION
Bachelor of Science in Computer Science | Example State University | 2021

CERTIFICATIONS
Google Associate Android Developer - Sample credential for testing only
''';

  Future<SelectedResume> createSample() async {
    final document = PdfDocument();
    final page = document.pages.add();
    final font = PdfStandardFont(PdfFontFamily.helvetica, 10);
    page.graphics.drawString(
      sampleText.trim(),
      font,
      bounds: Rect.fromLTWH(
        24,
        24,
        page.getClientSize().width - 48,
        page.getClientSize().height - 48,
      ),
      format: PdfStringFormat(lineSpacing: 3),
    );
    final bytes = await document.save();
    document.dispose();
    final file = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}fictional_flutter_resume.pdf',
    );
    await file.writeAsBytes(bytes, flush: true);
    return SelectedResume(
      name: 'fictional_flutter_resume.pdf',
      path: file.path,
      size: bytes.length,
      text: sampleText.trim(),
    );
  }

  Future<SelectedResume?> pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: false,
    );
    if (result == null) return null;
    final f = result.files.single;
    if (f.extension?.toLowerCase() != 'pdf' || f.path == null)
      throw const FormatException('Please select a PDF file.');
    if (f.size <= 0) throw const FormatException('The selected PDF is empty.');
    if (f.size > AppConstants.maxPdfBytes)
      throw const FormatException('The PDF must be 10 MB or smaller.');
    try {
      final bytes = await File(f.path!).readAsBytes();
      final document = PdfDocument(inputBytes: bytes);
      final text = PdfTextExtractor(document).extractText();
      document.dispose();
      if (text.trim().isEmpty)
        throw const FormatException(
          'No readable text found. Scanned PDFs need OCR before upload.',
        );
      return SelectedResume(
        name: f.name,
        path: f.path!,
        size: f.size,
        text: text,
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException(
        'This PDF is corrupted, protected, or could not be read.',
      );
    }
  }
}
