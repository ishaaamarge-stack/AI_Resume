# Secure Azure OpenAI analysis backend

This proxy calls the Azure OpenAI `gpt-4o` deployment and returns the JSON
expected by the Flutter app. Keep the API key on the server; never pass it
through `--dart-define` or place it in Dart source.

## Run locally

1. Copy `.env.example` to `.env` and add a newly rotated API key.
2. Export those environment values in your shell or hosting platform.
3. Run `npm install`, followed by `npm start`.
4. Confirm `GET /health` returns `{ "ok": true }`.
5. Run Flutter with `--dart-define=AI_BACKEND_URL=https://your-host/analyze`.

Deploy an HTTPS Firebase Cloud Function named `analyzeResume`. The Flutter app sends `resumeText`, `targetRole`, and `jobDescription`. Store the AI key only as a function secret (for example, Firebase Secret Manager), never in Dart or Firestore.

The function must authenticate requests in production, impose size/rate limits, instruct the model to return the exact JSON schema in `lib/models/analysis_result.dart`, validate its JSON, and return it with `Content-Type: application/json`. Its system instruction should include every AI rule in the product specification: analyze only supplied content, never invent facts or numbers, recommend removals only when present, distinguish detection from recommendations, use `[add metric]` placeholders, and return JSON only.

Run the app with `--dart-define=AI_BACKEND_URL=<deployed HTTPS URL>`. An empty value activates the local deterministic mock.
