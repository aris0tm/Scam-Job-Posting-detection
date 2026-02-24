from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from .analyzer import analyze_url
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="Fake Job Detector API",
    description="Detects fraudulent job postings using ML and heuristics",
    version="1.0.0"
)

# CORS middleware for frontend communication
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class UrlRequest(BaseModel):
    url: str

    class Config:
        json_schema_extra = {
            "example": {"url": "https://example.com/job-posting"}
        }


class AnalysisResponse(BaseModel):
    url: str
    label: str
    score: float
    confidence: str
    reasons: list
    sample_excerpt: str


@app.get("/health", tags=["Health"])
def health():
    """Health check endpoint"""
    return {"status": "ok", "message": "Fake Job Detector is running"}


@app.post("/analyze_url", response_model=AnalysisResponse, tags=["Analysis"])
def analyze(req: UrlRequest):
    """Analyze a job posting URL for fraudulent content."""
    try:
        logger.info(f"Analyzing URL: {req.url}")
        if not req.url.startswith(('http://', 'https://')):
            raise HTTPException(status_code=400, detail="URL must start with http:// or https://")
        
        result = analyze_url(req.url)
        logger.info(f"Analysis complete for {req.url}: {result['label']}")
        return result
    except HTTPException:
        raise
    except ValueError as e:
        logger.warning(f"Invalid URL: {req.url} - {str(e)}")
        raise HTTPException(status_code=400, detail=f"Invalid URL: {str(e)}")
    except TimeoutError:
        logger.error(f"Request timeout: {req.url}")
        raise HTTPException(status_code=504, detail="Website took too long to respond")
    except Exception as e:
        logger.error(f"Analysis error for {req.url}: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Error analyzing URL: {str(e)}")
