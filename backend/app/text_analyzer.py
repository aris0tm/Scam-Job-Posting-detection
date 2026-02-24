import re
from pathlib import Path
import joblib
from typing import Tuple
from functools import lru_cache

SUSPICIOUS_KEYWORDS = [
    'urgent', 'apply now', 'no experience', 'wire', 'western union', 'pay',
    'whatsapp', 'telegram', 'crypto', 'bitcoin', 'gift card', 'guaranteed',
    'commission', 'work from home', 'easy money', 'immediate start', 'no resume',
    'quick cash', 'high paying', 'minimal requirements', 'no interview'
]


# Load trained models if available
_MODEL_DIR = Path(__file__).parent / 'models'
_VECT_PATH = _MODEL_DIR / 'vectorizer.joblib'
_MODEL_PATH = _MODEL_DIR / 'model.joblib'
_VECT = None
_MODEL = None
if _VECT_PATH.exists() and _MODEL_PATH.exists():
    try:
        _VECT = joblib.load(_VECT_PATH)
        _MODEL = joblib.load(_MODEL_PATH)
    except Exception:
        _VECT = None
        _MODEL = None


@lru_cache(maxsize=128)
def classify_text(text: str) -> Tuple[str, float]:
    """Return (label, score) where label is 'fake'|'real' and score in [0,1].
    If a trained model exists, use it; otherwise fall back to heuristics.
    """
    if not text:
        return 'fake', 0.6

    t = text.lower()

    # model-based path
    if _VECT is not None and _MODEL is not None:
        X = _VECT.transform([t])
        try:
            proba = _MODEL.predict_proba(X)[0][1]
        except Exception:
            proba = float(_MODEL.predict(X)[0])
        label = 'fake' if proba >= 0.5 else 'real'
        return label, float(proba)

    # fallback heuristic scoring
    score = 0.0
    words = re.findall(r"\w+", t)
    n = max(1, len(words))

    matches = 0
    for kw in SUSPICIOUS_KEYWORDS:
        if kw in t:
            matches += 1

    score += matches * 0.15

    exclaims = t.count('!')
    if exclaims > 3:
        score += 0.1

    if n < 100:
        score += 0.1

    score = min(1.0, score)
    label = 'fake' if score >= 0.4 else 'real'
    return label, score
