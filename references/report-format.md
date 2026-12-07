# Report format

The report should be useful to a human who has to act on it, not a dump of raw data.

## Output order

1. **Chat summary** — 3–5 sentences with the highest-signal findings.
2. **Markdown report** — structured sections below.
3. **JSON** — machine-readable block for downstream use.
4. **Optional local HTML** — only if the user asks; never upload it.

## Markdown sections

### 1. Target overview

- Target type: group or person.
- Identifier: name / `chat_id` / `open_id` (redact if not needed).
- Time range and data sources.
- Member count / scope.
- What was skipped due to permissions or tool limitations.

### 2. Relationship map

- Who is central.
- Who talks to whom.
- Who owns which topic.
- Who is a bridge / interface to another team.
- Text description is mandatory; a diagram is optional.

### 3. Topics and trends

- Main themes in the time window.
- Recency and intensity.
- Shifts or recurring patterns.
- Open questions the group is trying to answer.

### 4. Atmosphere and sentiment

- Pressure / urgency.
- Praise / positive signals.
- Friction / conflict / ambiguity.
- Confidence of each read.

### 5. Communication strategy

- Who to approach first.
- What evidence to bring.
- What to avoid.
- Suggested channel / timing, if supported by data.

### 6. Raw-data appendix

- Minimal excerpts only.
- Redact emails, phone numbers, `open_id`s, and other identifiers when possible.
- Do not paste entire message threads.

## Facts, inference, and confidence

Label conclusions:

- **Fact** — directly supported by a readable record.
- **Inference** — a reasonable interpretation; include confidence.
- **Unknown** — data unavailable, ambiguous, or access denied.

Suggested confidence labels:

- `high` — multiple independent records, or an exact identifier match.
- `medium` — one strong record plus context.
- `low` — weak signals, same-name ambiguity, or inference from behavior only.

## JSON fields

Use a structure like this; keep values factual and redacted where possible.

```json
{
  "target": {
    "type": "<group|person>",
    "id": "<redacted_or_placeholder>",
    "name": "<display_name>",
    "time_range": {"start": "<ISO8601>", "end": "<ISO8601>"}
  },
  "scope": {
    "messages_collected": 0,
    "documents_collected": 0,
    "people_resolved": 0,
    "truncated": false,
    "skipped": []
  },
  "people": [
    {
      "label": "<role_or_alias>",
      "department": "<department_if_visible>",
      "role": "<current_role_if_visible>",
      "prior_context": "<prior_team_or_role_if_visible>",
      "confidence": "high|medium|low",
      "evidence": ["<short_fact>"]
    }
  ],
  "relationships": [
    {
      "from": "<label>",
      "to": "<label>",
      "type": "<manager|peer|collaborator|interface>",
      "evidence": "<short_fact>",
      "confidence": "high|medium|low"
    }
  ],
  "topics": [
    {
      "name": "<topic>",
      "trend": "<rising|stable|falling|unclear>",
      "evidence": "<short_fact>"
    }
  ],
  "signals": [
    {
      "type": "<pressure|praise|friction|ambiguity|other>",
      "description": "<short_description>",
      "confidence": "high|medium|low"
    }
  ],
  "risks_and_gaps": [
    {
      "item": "<what_is_missing_or_uncertain>",
      "impact": "<why_it_matters>"
    }
  ],
  "sources": [
    {
      "title": "<document_or_chat_title>",
      "kind": "<chat|doc|wiki|sheet|profile>",
      "note": "<why_it_matters>"
    }
  ]
}
```

Do not include tokens, cookies, App IDs, or full auth status.

## HTML output

If the user asks for HTML:

- Produce a single self-contained file.
- Keep the same sections as the Markdown report.
- Generate **static HTML only**; do not generate any `<script>`.
- **Escape all Feishu-derived fields** (`&`, `<`, `>`, `"`, `'`) at generation time before inserting them into HTML. Do not insert raw HTML from scouted content.
- **Do not generate** `<script>` tags, `on*` event attributes, `javascript:` / `data:` / `vbscript:` links, or external resources.
- Add a strict CSP in `<head>`:
  ```html
  <meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; img-src data:; base-uri 'none'; form-action 'none';">
  ```
- Add print-friendly CSS (A4, avoid breaking tables/cards).
- Ship no filled sample; use the user's actual scoped data.
- Default local output path: `reports/` (already gitignored).
- Store locally; do not upload to Feishu or any external service.

## Quality bar

- Lead with conclusions, then evidence.
- Quantify where possible; avoid vague adjectives.
- Separate “what we know” from “what we think”.
- State what was skipped.
- Never present a guess as a fact.
