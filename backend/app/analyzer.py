import requests
from bs4 import BeautifulSoup
from .text_analyzer import classify_text
from urllib.parse import urlparse
import re
import logging

logger = logging.getLogger(__name__)


def fetch_text(url, timeout=8):
    """Fetch and parse text from a URL with proper error handling."""
    try:
        headers = {
            "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
        }
        r = requests.get(url, headers=headers, timeout=timeout, allow_redirects=True)
        r.raise_for_status()
        
        if 'text/html' not in r.headers.get('content-type', ''):
            raise ValueError("URL does not contain HTML content")
        
        soup = BeautifulSoup(r.text, "html.parser")
        for s in soup(['script', 'style', 'noscript']):
            s.decompose()
        text = ' '.join(filter(None, (p.get_text(separator=' ', strip=True) for p in soup.find_all(['p','li','h1','h2','h3']))))
        
        if not text or len(text.strip()) < 10:
            logger.warning(f"Very little text extracted from {url}")
        
        return text, soup
    except requests.exceptions.Timeout:
        raise TimeoutError(f"Website took too long to load (timeout: {timeout}s)")


    except requests.exceptions.Timeout:
        raise TimeoutError(f"Website took too long to load (timeout: {timeout}s)")
    except requests.exceptions.RequestException as e:
        raise ValueError(f"Failed to fetch URL: {str(e)}")


def analyze_url(url: str):
    """Comprehensive analysis of a job posting URL."""
    try:
        text, soup = fetch_text(url)
    except (TimeoutError, ValueError) as e:
        logger.error(f"Failed to fetch {url}: {str(e)}")
        raise
    
    label, score = classify_text(text)
    reasons = []
    domain = urlparse(url).netloc.lower()
    
    # Domain reputation checks
    free_email_domains = ['gmail.com', 'yahoo.com', 'hotmail.com', 'outlook.com', 'aol.com']
    if any(domain in d for d in free_email_domains):
        reasons.append('🚩 Uses free email domain in link')
    
    # Keyword analysis
    if score > 0.4:
        reasons.append('⚠️  Suspicious keywords detected (urgent, easy money, wire transfers, etc.)')
    
    # Company info check
    page_text = text.lower()
    missing_info = []
    if 'contact' not in page_text:
        missing_info.append('contact')
    if 'about' not in page_text:
        missing_info.append('about')
    if 'company' not in page_text:
        missing_info.append('company')
    if len(missing_info) >= 2:
        reasons.append(f'⚠️  Missing critical info: {", ".join(missing_info)}')
    
    # Payment method checks
    suspicious_payments = ['western union', 'paypal.me', 'gift card', 'wire transfer', 'bitcoin']
    if any(pay in page_text for pay in suspicious_payments):
        reasons.append('🚩 Suspicious payment method mentioned')
    
    # Contact method checks
    if 'whatsapp' in page_text or 'telegram' in page_text:
        if re.search(r"\b\+?\d{6,}\b", page_text):
            reasons.append('🚩 Contact requested over messaging apps (WhatsApp/Telegram)')
    
    # Page length analysis
    word_count = len(page_text.split())
    if word_count < 80:
        reasons.append('⚠️  Very short posting (potentially low effort)')
    
    # Calculation confidence
    def get_confidence(score, reasons_count):
        """Determine confidence level based on score and reason count."""
        if score >= 0.7 or reasons_count >= 3:
            return 'high'
        elif score >= 0.4 or reasons_count >= 2:
            return 'medium'
        else:
            return 'low'
    
    suspicious = len(reasons) > 0 or label == 'fake'
    confidence = get_confidence(score, len(reasons))
    
    return {
        'url': url,
        'label': 'fake' if suspicious else 'real',
        'score': float(score),
        'confidence': confidence,
        'reasons': reasons,
        'sample_excerpt': text[:800]
    }
