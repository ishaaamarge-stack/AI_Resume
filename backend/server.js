import 'dotenv/config';
import express from 'express';

const app = express();
const port = Number(process.env.PORT || 8080);
const azureEndpoint =
  'https://rakesh.openai.azure.com/openai/deployments/gpt-4o/chat/completions?api-version=2025-01-01-preview';

app.use(express.json({ limit: '2mb' }));

const systemPrompt = `You are a precise resume reviewer. Return only one valid JSON object with this exact shape:
{
  "overallScore": 0, "rating": "", "overallFeedback": "", "atsScore": 0, "jobMatchScore": 0,
  "sectionScores": {"contactInformation":0,"professionalSummary":0,"education":0,"skills":0,"experience":0,"projects":0,"certifications":0,"achievements":0,"formatting":0,"grammar":0,"jobRelevance":0},
  "strengths": [], "missingSections": [],
  "changesRequired": [{"problem":"","reason":"","suggestion":"","priority":"High|Medium|Low"}],
  "contentToAdd": [], "contentToRemove": [],
  "skillsAnalysis": {"detectedSkills":[],"strongSkills":[],"missingSkills":[],"skillsNeedingProof":[],"irrelevantSkills":[],"recommendedSkills":[]},
  "keywordAnalysis": {"matchedKeywords":[],"missingKeywords":[],"recommendations":[]},
  "grammarIssues": [{"original":"","improved":"","explanation":""}],
  "weakPhrases": [{"original":"","suggested":""}], "improvedSummary": "",
  "projectImprovements": [{"projectName":"","originalDescription":"","problem":"","improvedDescription":""}],
  "atsIssues": [], "recommendedSectionOrder": [], "finalActionPlan": []
}
Use integer scores from 0 to 100. Analyze only supplied content. Never invent facts, skills, achievements, or numbers. Recommend removal only for content actually present. Distinguish detected skills from recommendations. Use [add metric] when a real metric is needed.

Provide a substantive detailed analysis:
- overallFeedback: 3 to 5 specific sentences.
- strengths: 3 to 6 evidence-based items.
- changesRequired: 4 to 8 items when supported by the resume; each reason and suggestion must be actionable.
- contentToAdd and contentToRemove: only resume-specific findings, not generic filler.
- skillsAnalysis: populate every applicable list and never claim a recommended skill was detected.
- keywordAnalysis: compare with the supplied job description when present; otherwise use target-role terminology carefully.
- grammarIssues and weakPhrases: quote only text that actually appears in the resume.
- improvedSummary: one polished summary based only on supplied facts, with [add metric] placeholders where needed.
- projectImprovements: one entry per identifiable project, including a complete improved description.
- atsIssues: specific formatting or parsing risks supported by the extracted content.
- finalActionPlan: 5 to 8 ordered, concrete steps.
Use empty arrays when a category genuinely has no finding. Do not omit keys. Return JSON only.`;

app.get('/health', (_request, response) => response.json({ ok: true }));

app.post('/analyze', async (request, response) => {
  const apiKey = process.env.AZURE_OPENAI_API_KEY;
  if (!apiKey) {
    return response.status(500).json({ error: 'AI service is not configured.' });
  }

  const { resumeText, targetRole, jobDescription = '' } = request.body ?? {};
  if (typeof resumeText !== 'string' || !resumeText.trim()) {
    return response.status(400).json({ error: 'resumeText is required.' });
  }
  if (resumeText.length > 120000) {
    return response.status(413).json({ error: 'Resume text is too large.' });
  }

  try {
    const azureResponse = await fetch(azureEndpoint, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'api-key': apiKey },
      body: JSON.stringify({
        messages: [
          { role: 'system', content: systemPrompt },
          {
            role: 'user',
            content: `Target role: ${targetRole || 'Not specified'}\nJob description: ${jobDescription || 'Not supplied'}\n\nResume:\n${resumeText}`,
          },
        ],
        temperature: 0.2,
        max_completion_tokens: 6000,
        response_format: { type: 'json_object' },
      }),
    });

    if (!azureResponse.ok) {
      const detail = await azureResponse.text();
      console.error(`Azure OpenAI ${azureResponse.status}: ${detail.slice(0, 500)}`);
      return response.status(502).json({ error: 'AI analysis request failed.' });
    }

    const payload = await azureResponse.json();
    const content = payload?.choices?.[0]?.message?.content;
    if (typeof content !== 'string') {
      return response.status(502).json({ error: 'AI returned no analysis.' });
    }
    return response.json(JSON.parse(content));
  } catch (error) {
    console.error(error);
    return response.status(502).json({ error: 'Unable to complete analysis.' });
  }
});

app.listen(port, () => console.log(`ResumeIQ backend listening on ${port}`));
