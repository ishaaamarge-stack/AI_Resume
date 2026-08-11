import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/analysis_result.dart';
import '../constants/app_constants.dart';

class AiService {
  Future<AnalysisResult> analyze({
    required String resumeText,
    required String role,
    String? jobDescription,
  }) async {
    if (resumeText.trim().isEmpty)
      throw const FormatException('No readable text was found in this PDF.');
    if (AppConstants.backendUrl.isEmpty) {
      await Future<void>.delayed(const Duration(seconds: 3));
      return _mock(resumeText, role, jobDescription ?? '');
    }
    final response = await http
        .post(
          Uri.parse(AppConstants.backendUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'resumeText': resumeText,
            'targetRole': role,
            'jobDescription': jobDescription ?? '',
          }),
        )
        .timeout(const Duration(seconds: 60));
    if (response.statusCode < 200 || response.statusCode >= 300)
      throw Exception(
        'Analysis service returned ${response.statusCode}. Please retry.',
      );
    try {
      return AnalysisResult.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } on FormatException {
      throw const FormatException(
        'The analysis service returned invalid JSON.',
      );
    }
  }

  AnalysisResult _mock(String text, String role, String jd) {
    final lower = text.toLowerCase();
    bool has(String value) => lower.contains(value);
    final detected = [
      'Flutter',
      'Dart',
      'Firebase',
      'Python',
      'JavaScript',
      'SQL',
      'Git',
    ].where((e) => has(e.toLowerCase())).toList();
    final missing = <String>[];
    if (!has('summary') && !has('profile')) missing.add('Professional summary');
    if (!has('linkedin')) missing.add('LinkedIn profile');
    if (!has('github')) missing.add('GitHub profile');
    if (!has('project')) missing.add('Projects');
    final score = (58 + detected.length * 4 - missing.length * 3).clamp(35, 88);
    return AnalysisResult.fromJson({
      'overallScore': score,
      'rating': score >= 80
          ? 'Very Good'
          : score >= 65
              ? 'Good'
              : 'Average',
      'overallFeedback':
          'Your resume has a usable foundation for $role. Strengthen evidence, role language, and section clarity.',
      'atsScore': 72,
      'jobMatchScore': jd.isEmpty ? 68 : 64,
      'sectionScores': {
        'contactInformation': has('@') ? 85 : 55,
        'professionalSummary': has('summary') ? 72 : 20,
        'education': has('education') ? 80 : 35,
        'skills': detected.isNotEmpty ? 78 : 35,
        'experience': has('experience') ? 70 : 40,
        'projects': has('project') ? 74 : 25,
        'certifications': has('certif') ? 75 : 25,
        'achievements': has('achievement') ? 70 : 25,
        'formatting': 76,
        'grammar': 80,
        'jobRelevance': 68,
      },
      'strengths': [
        if (detected.isNotEmpty)
          'Relevant technical skills are clearly detectable',
        'The PDF contains readable selectable text',
      ],
      'missingSections': missing,
      'changesRequired': [
        {
          'problem': 'Some statements may lack outcomes',
          'reason': 'Recruiters need evidence of your contribution.',
          'suggestion':
              'Add the result or scope after each action; use [add metric] until you can provide the real value.',
          'priority': 'High',
        },
        {
          'problem': 'Skills are not clearly grouped',
          'reason': 'Scanning and ATS matching become harder.',
          'suggestion':
              'Group skills under Languages, Frameworks, Tools, and Platforms using only skills you have.',
          'priority': 'Medium',
        },
      ],
      'contentToAdd': [
        'Role-specific summary for $role',
        'Evidence or outcomes for major projects',
      ],
      'contentToRemove': [
        if (has('references available upon request'))
          '“References available upon request”',
      ],
      'skillsAnalysis': {
        'detectedSkills': detected,
        'strongSkills': detected.take(3).toList(),
        'missingSkills': ['Add only role requirements you genuinely possess'],
        'skillsNeedingProof': detected,
        'irrelevantSkills': [],
        'recommendedSkills': [
          'Review current $role job listings and choose one recurring skill to learn',
        ],
      },
      'keywordAnalysis': {
        'matchedKeywords': detected,
        'missingKeywords': jd.isEmpty
            ? ['Role-specific tooling', 'Testing', 'Collaboration']
            : ['Compare against the supplied job description'],
        'recommendations': [
          'Use missing terms only where they accurately describe existing work; never stuff keywords.',
        ],
      },
      'grammarIssues': [],
      'weakPhrases': [
        if (has('worked on'))
          {
            'original': 'Worked on',
            'suggested': 'Developed / Implemented / Collaborated on',
          },
      ],
      'improvedSummary':
          'Aspiring $role with hands-on experience using ${detected.isEmpty ? 'relevant tools and technologies' : detected.join(', ')}. Demonstrates practical problem-solving through academic and personal work, with a focus on clear, maintainable solutions.',
      'projectImprovements': [],
      'atsIssues': [
        'Keep a single-column layout',
        'Use standard headings and selectable text',
        'Avoid icons as the only label for contact details',
      ],
      'recommendedSectionOrder': [
        'Contact information',
        'Professional summary',
        'Technical skills',
        'Projects',
        'Experience / internships',
        'Education',
        'Certifications',
        'Achievements',
      ],
      'finalActionPlan': [
        'Complete all high-priority changes',
        'Add proof to detected skills',
        'Tailor the summary and keywords for $role',
        'Proofread and export a text-selectable PDF',
      ],
    });
  }
}
