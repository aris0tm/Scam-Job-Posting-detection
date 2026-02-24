# 🔧 Fake Job Detector - API Documentation

Complete REST API documentation for the Fake Job Detector backend service.

---

## Base URL

```
http://localhost:8000
```

## Interactive API Playground

Access the interactive Swagger UI at:
```
http://localhost:8000/docs
```

---

## Endpoints

### 1. Analyze Job Posting URL

Analyzes a job posting URL for fraudulent content.

**HTTP Method**: `POST`

**Endpoint**: `/analyze_url`

**Content-Type**: `application/json`

#### Request

```json
{
  "url": "string (required)"
}
```

**Parameters**:
| Name | Type | Required | Description |
|------|------|----------|-------------|
| `url` | string | Yes | Full URL of the job posting page. Must start with `http://` or `https://` |

**Example Request**:
```bash
curl -X POST http://localhost:8000/analyze_url \
  -H "Content-Type: application/json" \
  -d '{"url": "https://example.com/job-posting-123"}'
```

#### Response (Success - 200 OK)

```json
{
  "url": "https://example.com/job-posting-123",
  "label": "fake",
  "score": 0.72,
  "confidence": "high",
  "reasons": [
    "🚩 Uses free email domain in link",
    "⚠️ Suspicious keywords detected (urgent, easy money, wire transfers, etc.)",
    "🚩 Mentions third-party payment services",
    "⚠️ Very short posting (potentially low effort)"
  ],
  "sample_excerpt": "Earn easy money quickly! Apply now via WhatsApp...[800 chars]..."
}
```

**Response Fields**:
| Field | Type | Description |
|-------|------|-------------|
| `url` | string | The analyzed URL (echoed from request) |
| `label` | string | Classification result: `"fake"` or `"real"` |
| `score` | number | Suspicion score from 0.0 (legitimate) to 1.0 (suspicious) |
| `confidence` | string | Confidence level: `"high"`, `"medium"`, or `"low"` |
| `reasons` | array[string] | List of detected red flags with emoji indicators |
| `sample_excerpt` | string | First 800 characters of the job posting text |

#### Response Examples

**Highly Suspicious Posting**:
```json
{
  "url": "https://fake-job-site.com/easy-money",
  "label": "fake",
  "score": 0.91,
  "confidence": "high",
  "reasons": [
    "🚩 Uses free email domain in link",
    "🚩 Suspicious keywords detected (urgent, easy money, wire transfers, guaranteed income)",
    "🚩 Mentions third-party payment services",
    "🚩 Contact requested over messaging apps (WhatsApp/Telegram)",
    "⚠️ Very short posting (potentially low effort)"
  ],
  "sample_excerpt": "Earn $5000/week with ZERO experience needed! Work from home! Apply immediately via WhatsApp +1-555-1234. No resume required. Payment via Bitcoin or Western Union..."
}
```

**Legitimate Posting**:
```json
{
  "url": "https://legitimate-company.com/careers/senior-engineer",
  "label": "real",
  "score": 0.15,
  "confidence": "high",
  "reasons": [],
  "sample_excerpt": "Senior Software Engineer at Acme Corp. We are looking for an experienced software engineer to join our team. Requirements: 5+ years of experience with Java/Python, BS in Computer Science or equivalent..."
}
```

**Medium Suspicion**:
```json
{
  "url": "https://job-board.com/posting/456",
  "label": "fake",
  "score": 0.45,
  "confidence": "medium",
  "reasons": [
    "⚠️ Suspicious keywords detected (urgent, apply now, guaranteed)",
    "⚠️ Very short posting (potentially low effort)"
  ],
  "sample_excerpt": "Urgent! Hiring now! Apply immediately! Work from home opportunity. Great commission structure..."
}
```

#### Error Responses

**400 Bad Request** - Invalid or missing URL:
```json
{
  "detail": "URL must start with http:// or https://"
}
```

**504 Gateway Timeout** - Website took too long to respond:
```json
{
  "detail": "Website took too long to respond (timeout: 8s)"
}
```

**500 Internal Server Error** - Server-side error:
```json
{
  "detail": "Error analyzing URL: Connection refused"
}
```

---

### 2. Health Check

Service availability and status endpoint.

**HTTP Method**: `GET`

**Endpoint**: `/health`

**Content-Type**: `application/json`

#### Request

No parameters required.

```bash
curl http://localhost:8000/health
```

#### Response (Success - 200 OK)

```json
{
  "status": "ok",
  "message": "Fake Job Detector is running"
}
```

---

## Confidence Score Interpretation

The detector assigns a confidence level based on:

### Score Ranges
- **Score 0.0 - 0.4**: **Low Suspicion** → Likely legitimate
- **Score 0.4 - 0.7**: **Medium Suspicion** → Watch out for red flags
- **Score 0.7 - 1.0**: **High Suspicion** → Very likely fraudulent

### Confidence Levels
- **High**: Score ≥ 0.7 OR ≥3 red flags detected
- **Medium**: Score ≥ 0.4 OR ≥2 red flags detected
- **Low**: Score < 0.4 OR < 2 red flags detected

---

## Red Flag Categories

### 🚩 Critical Red Flags (High Risk)

- **Free Email Domains**: Using Gmail, Yahoo, Hotmail, etc. for official company contact
- **Suspicious Payment Methods**: Western Union, MoneyGram, Bitcoin, gift cards, PayPal.me
- **Missing Company Info**: No "About", "Company", or official contact details
- **Messaging-Only Contact**: WhatsApp or Telegram as sole contact method

### ⚠️ Medium Red Flags

- **Suspicious Keywords**: urgent, apply now, easy money, guaranteed income, work from home, no experience needed
- **Excessive Punctuation**: More than 3 exclamation marks
- **Very Short Posting**: Less than 80 words
- **Generic Language**: No specific job details or company information

### ℹ️ Positive Indicators (Lower Score)

- Professional language and structure
- Clear company information and contact methods
- Specific job requirements and qualifications
- Multiple contact channels offered
- Professional email domain

---

## Detection Algorithm

### Step 1: Keyword Analysis
- Scans text for 25+ suspicious keywords
- Counts keyword occurrences
- Checks for excessive punctuation
- Analyzes text length and structure

### Step 2: ML Classification (if model available)
- Text is vectorized using pre-trained vectorizer
- Scikit-learn model predicts probability
- Returns prediction score (0.0-1.0)

### Step 3: Domain Reputation Check
- Checks domain against known free email providers
- Flags suspicious domain patterns
- Verifies domain matches company name

### Step 4: Payment & Contact Analysis
- Identifies risky payment methods
- Detects messaging-app-only contact
- Flags unusual contact patterns

### Step 5: Content Analysis
- Checks for company information presence
- Verifies contact/about sections exist
- Analyzes page structure and professionalism

### Step 6: Final Score Calculation
- Combines all signals
- Assigns confidence level
- Generates explanation for each flag

---

## Rate Limiting

Currently **no rate limiting** is implemented. Production deployments should add:
- Per-IP rate limiting
- API key authentication
- Request queuing

---

## CORS (Cross-Origin Resource Sharing)

**CORS is enabled** with permissive settings for development:

```
Allow-Origin: *
Allow-Methods: GET, POST, OPTIONS
Allow-Headers: *
```

For production, restrict to specific origins:
```python
allow_origins=["https://yourdomain.com"]
```

---

## Error Codes

| Code | Name | Description |
|------|------|-------------|
| 200 | OK | Request successful, analysis completed |
| 400 | Bad Request | Invalid URL format or missing parameter |
| 500 | Internal Server Error | Backend processing error |
| 503 | Service Unavailable | Backend service is down |
| 504 | Gateway Timeout | Website took too long to respond |

---

## Request/Response Examples

### Example 1: Clearly Fraudulent

**Request**:
```bash
curl -X POST http://localhost:8000/analyze_url \
  -H "Content-Type: application/json" \
  -d '{"url": "https://scam-job-site.com/earn-5000-week"}'
```

**Response**:
```json
{
  "url": "https://scam-job-site.com/earn-5000-week",
  "label": "fake",
  "score": 0.95,
  "confidence": "high",
  "reasons": [
    "🚩 Uses free email domain in link",
    "🚩 Suspicious keywords detected (urgent, easy money, guaranteed income, immediate start)",
    "🚩 Mentions third-party payment services",
    "🚩 Contact requested over messaging apps (WhatsApp/Telegram)",
    "⚠️ Very short posting (potentially low effort)"
  ],
  "sample_excerpt": "Earn $5000 per WEEK!!! NO EXPERIENCE NEEDED! Apply NOW via WhatsApp! Send Bitcoin or Google Play cards..."
}
```

### Example 2: Legitimate Job Post

**Request**:
```bash
curl -X POST http://localhost:8000/analyze_url \
  -H "Content-Type: application/json" \
  -d '{"url": "https://google.com/careers/engineering-roles/senior-software-engineer"}'
```

**Response**:
```json
{
  "url": "https://google.com/careers/engineering-roles/senior-software-engineer",
  "label": "real",
  "score": 0.05,
  "confidence": "high",
  "reasons": [],
  "sample_excerpt": "Senior Software Engineer at Google. Google is an equal opportunity employer and values diversity in its workforce. For US locations, Google provides a comprehensive benefits package..."
}
```

---

## Python Example Usage

```python
import requests

# Analyze URL
url = "https://example.com/job-posting"
response = requests.post(
    "http://localhost:8000/analyze_url",
    json={"url": url}
)

result = response.json()

# Check if fraudulent
if result["label"] == "fake":
    print(f"⚠️  Suspicious job posting detected!")
    print(f"Confidence: {result['confidence']}")
    print(f"Score: {result['score']:.1%}")
    print("Red Flags:")
    for reason in result["reasons"]:
        print(f"  {reason}")
else:
    print(f"✓ Posting appears legitimate")

# Get health status
health = requests.get("http://localhost:8000/health").json()
print(f"Backend status: {health['status']}")
```

---

## JavaScript/Fetch Example Usage

```javascript
async function analyzeJobPosting(url) {
  try {
    const response = await fetch('/api/analyze', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ url: url })
    });

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const result = await response.json();

    console.log(`Analysis: ${result.label.toUpperCase()}`);
    console.log(`Score: ${(result.score * 100).toFixed(1)}%`);
    console.log(`Confidence: ${result.confidence}`);
    
    if (result.reasons.length > 0) {
      console.log('Red Flags:');
      result.reasons.forEach(reason => {
        console.log(`  ${reason}`);
      });
    }

    return result;
  } catch (error) {
    console.error('Error:', error);
  }
}

// Usage
analyzeJobPosting('https://example.com/job-posting');
```

---

## Batch Analysis (Planned Feature)

Future releases will support batch analysis:

```bash
POST /analyze_batch
Content-Type: application/json

{
  "urls": [
    "https://example1.com/job",
    "https://example2.com/job",
    "https://example3.com/job"
  ]
}
```

---

## Version History

| Version | Date | Notes |
|---------|------|-------|
| 1.0.0 | Feb 24, 2026 | Initial release - Single URL analysis |
| 1.1.0 | (planned) | Batch analysis, caching improvements |
| 1.2.0 | (planned) | User accounts, result history |
| 2.0.0 | (planned) | Advanced NLP, entity extraction |

---

## Support

- **Issues**: Report via GitHub
- **API Questions**: Check interactive docs at `/docs`
- **Feature Requests**: Contact development team

---

**Last Updated**: February 24, 2026  
**API Version**: 1.0.0  
**Status**: Production Ready ✅
