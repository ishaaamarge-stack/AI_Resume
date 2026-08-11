class AnalysisResult {
  final int overallScore, atsScore, jobMatchScore;
  final String rating, overallFeedback, improvedSummary;
  final SectionScores sectionScores;
  final List<String> strengths,
      missingSections,
      contentToAdd,
      contentToRemove,
      atsIssues,
      recommendedSectionOrder,
      finalActionPlan;
  final List<ChangeRequired> changesRequired;
  final SkillsAnalysis skillsAnalysis;
  final KeywordAnalysis keywordAnalysis;
  final List<GrammarIssue> grammarIssues;
  final List<WeakPhrase> weakPhrases;
  final List<ProjectImprovement> projectImprovements;

  const AnalysisResult({
    required this.overallScore,
    required this.rating,
    required this.overallFeedback,
    required this.atsScore,
    required this.jobMatchScore,
    required this.sectionScores,
    required this.strengths,
    required this.missingSections,
    required this.changesRequired,
    required this.contentToAdd,
    required this.contentToRemove,
    required this.skillsAnalysis,
    required this.keywordAnalysis,
    required this.grammarIssues,
    required this.weakPhrases,
    required this.improvedSummary,
    required this.projectImprovements,
    required this.atsIssues,
    required this.recommendedSectionOrder,
    required this.finalActionPlan,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> j) => AnalysisResult(
        overallScore: _i(j['overallScore']),
        rating: _s(j['rating']),
        overallFeedback: _s(j['overallFeedback']),
        atsScore: _i(j['atsScore']),
        jobMatchScore: _i(j['jobMatchScore']),
        sectionScores: SectionScores.fromJson(_m(j['sectionScores'])),
        strengths: _ls(j['strengths']),
        missingSections: _ls(j['missingSections']),
        changesRequired: _lo(j['changesRequired'], ChangeRequired.fromJson),
        contentToAdd: _ls(j['contentToAdd']),
        contentToRemove: _ls(j['contentToRemove']),
        skillsAnalysis: SkillsAnalysis.fromJson(_m(j['skillsAnalysis'])),
        keywordAnalysis: KeywordAnalysis.fromJson(_m(j['keywordAnalysis'])),
        grammarIssues: _lo(j['grammarIssues'], GrammarIssue.fromJson),
        weakPhrases: _lo(j['weakPhrases'], WeakPhrase.fromJson),
        improvedSummary: _s(j['improvedSummary']),
        projectImprovements: _lo(
          j['projectImprovements'],
          ProjectImprovement.fromJson,
        ),
        atsIssues: _ls(j['atsIssues']),
        recommendedSectionOrder: _ls(j['recommendedSectionOrder']),
        finalActionPlan: _ls(j['finalActionPlan']),
      );

  Map<String, dynamic> toJson() => {
        'overallScore': overallScore,
        'rating': rating,
        'overallFeedback': overallFeedback,
        'atsScore': atsScore,
        'jobMatchScore': jobMatchScore,
        'sectionScores': sectionScores.toJson(),
        'strengths': strengths,
        'missingSections': missingSections,
        'changesRequired': changesRequired.map((e) => e.toJson()).toList(),
        'contentToAdd': contentToAdd,
        'contentToRemove': contentToRemove,
        'skillsAnalysis': skillsAnalysis.toJson(),
        'keywordAnalysis': keywordAnalysis.toJson(),
        'grammarIssues': grammarIssues.map((e) => e.toJson()).toList(),
        'weakPhrases': weakPhrases.map((e) => e.toJson()).toList(),
        'improvedSummary': improvedSummary,
        'projectImprovements':
            projectImprovements.map((e) => e.toJson()).toList(),
        'atsIssues': atsIssues,
        'recommendedSectionOrder': recommendedSectionOrder,
        'finalActionPlan': finalActionPlan,
      };
}

int _i(dynamic v) => v is num
    ? v.toInt().clamp(0, 100).toInt()
    : int.tryParse('$v')?.clamp(0, 100).toInt() ?? 0;
String _s(dynamic v) => v?.toString() ?? '';
Map<String, dynamic> _m(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : {};
List<String> _ls(dynamic v) =>
    v is List ? v.map(_s).where((e) => e.isNotEmpty).toList() : [];
List<T> _lo<T>(dynamic v, T Function(Map<String, dynamic>) f) => v is List
    ? v.whereType<Map>().map((e) => f(Map<String, dynamic>.from(e))).toList()
    : [];

class SectionScores {
  final int contactInformation,
      professionalSummary,
      education,
      skills,
      experience,
      projects,
      certifications,
      achievements,
      formatting,
      grammar,
      jobRelevance;
  const SectionScores({
    required this.contactInformation,
    required this.professionalSummary,
    required this.education,
    required this.skills,
    required this.experience,
    required this.projects,
    required this.certifications,
    required this.achievements,
    required this.formatting,
    required this.grammar,
    required this.jobRelevance,
  });
  factory SectionScores.fromJson(Map<String, dynamic> j) => SectionScores(
        contactInformation: _i(j['contactInformation']),
        professionalSummary: _i(j['professionalSummary']),
        education: _i(j['education']),
        skills: _i(j['skills']),
        experience: _i(j['experience']),
        projects: _i(j['projects']),
        certifications: _i(j['certifications']),
        achievements: _i(j['achievements']),
        formatting: _i(j['formatting']),
        grammar: _i(j['grammar']),
        jobRelevance: _i(j['jobRelevance']),
      );
  Map<String, int> toJson() => {
        'contactInformation': contactInformation,
        'professionalSummary': professionalSummary,
        'education': education,
        'skills': skills,
        'experience': experience,
        'projects': projects,
        'certifications': certifications,
        'achievements': achievements,
        'formatting': formatting,
        'grammar': grammar,
        'jobRelevance': jobRelevance,
      };
}

class ChangeRequired {
  final String problem, reason, suggestion, priority;
  const ChangeRequired({
    required this.problem,
    required this.reason,
    required this.suggestion,
    required this.priority,
  });
  factory ChangeRequired.fromJson(Map<String, dynamic> j) => ChangeRequired(
        problem: _s(j['problem']),
        reason: _s(j['reason']),
        suggestion: _s(j['suggestion']),
        priority: _s(j['priority']),
      );
  Map<String, String> toJson() => {
        'problem': problem,
        'reason': reason,
        'suggestion': suggestion,
        'priority': priority,
      };
}

class SkillsAnalysis {
  final List<String> detectedSkills,
      strongSkills,
      missingSkills,
      skillsNeedingProof,
      irrelevantSkills,
      recommendedSkills;
  const SkillsAnalysis({
    required this.detectedSkills,
    required this.strongSkills,
    required this.missingSkills,
    required this.skillsNeedingProof,
    required this.irrelevantSkills,
    required this.recommendedSkills,
  });
  factory SkillsAnalysis.fromJson(Map<String, dynamic> j) => SkillsAnalysis(
        detectedSkills: _ls(j['detectedSkills']),
        strongSkills: _ls(j['strongSkills']),
        missingSkills: _ls(j['missingSkills']),
        skillsNeedingProof: _ls(j['skillsNeedingProof']),
        irrelevantSkills: _ls(j['irrelevantSkills']),
        recommendedSkills: _ls(j['recommendedSkills']),
      );
  Map<String, dynamic> toJson() => {
        'detectedSkills': detectedSkills,
        'strongSkills': strongSkills,
        'missingSkills': missingSkills,
        'skillsNeedingProof': skillsNeedingProof,
        'irrelevantSkills': irrelevantSkills,
        'recommendedSkills': recommendedSkills,
      };
}

class KeywordAnalysis {
  final List<String> matchedKeywords, missingKeywords, recommendations;
  const KeywordAnalysis({
    required this.matchedKeywords,
    required this.missingKeywords,
    required this.recommendations,
  });
  factory KeywordAnalysis.fromJson(Map<String, dynamic> j) => KeywordAnalysis(
        matchedKeywords: _ls(j['matchedKeywords']),
        missingKeywords: _ls(j['missingKeywords']),
        recommendations: _ls(j['recommendations']),
      );
  Map<String, dynamic> toJson() => {
        'matchedKeywords': matchedKeywords,
        'missingKeywords': missingKeywords,
        'recommendations': recommendations,
      };
}

class GrammarIssue {
  final String original, improved, explanation;
  const GrammarIssue({
    required this.original,
    required this.improved,
    required this.explanation,
  });
  factory GrammarIssue.fromJson(Map<String, dynamic> j) => GrammarIssue(
        original: _s(j['original']),
        improved: _s(j['improved']),
        explanation: _s(j['explanation']),
      );
  Map<String, String> toJson() => {
        'original': original,
        'improved': improved,
        'explanation': explanation,
      };
}

class WeakPhrase {
  final String original, suggested;
  const WeakPhrase({required this.original, required this.suggested});
  factory WeakPhrase.fromJson(Map<String, dynamic> j) =>
      WeakPhrase(original: _s(j['original']), suggested: _s(j['suggested']));
  Map<String, String> toJson() => {
        'original': original,
        'suggested': suggested,
      };
}

class ProjectImprovement {
  final String projectName, originalDescription, problem, improvedDescription;
  const ProjectImprovement({
    required this.projectName,
    required this.originalDescription,
    required this.problem,
    required this.improvedDescription,
  });
  factory ProjectImprovement.fromJson(Map<String, dynamic> j) =>
      ProjectImprovement(
        projectName: _s(j['projectName']),
        originalDescription: _s(j['originalDescription']),
        problem: _s(j['problem']),
        improvedDescription: _s(j['improvedDescription']),
      );
  Map<String, String> toJson() => {
        'projectName': projectName,
        'originalDescription': originalDescription,
        'problem': problem,
        'improvedDescription': improvedDescription,
      };
}
