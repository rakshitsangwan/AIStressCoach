# Backend API (frontend contract)
POST /ai/session { "user_id":"<uuid>", "type":"breathing"|"journaling", "context":{} }
Response: { "session_id":"<id>", "script":"...", "duration_seconds":120 }
POST /ai/analyze_journal { "user_id":"<uuid>", "text":"..." }
Response: { "sentiment":"positive|negative|neutral", "score":0.0, "recommendations":["..."] }
