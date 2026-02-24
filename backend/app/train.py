"""
Train a small TF-IDF + LogisticRegression model on synthetic data
Run: python app/train.py
This will write `models/vectorizer.joblib` and `models/model.joblib`.
"""
from pathlib import Path
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline
import joblib

MODEL_DIR = Path(__file__).parent / 'models'
MODEL_DIR.mkdir(exist_ok=True)

REAL_EXAMPLES = [
    "We are a growing software company looking for a senior backend engineer. Competitive salary and benefits. Contact HR at hr@company.com.",
    "Join our R&D team. Established company, full-time position, relocation available. Apply via careers page.",
]

FAKE_EXAMPLES = [
    "Earn easy money, no experience required! Apply now and send payment via Western Union. Immediate start.",
    "Work from home, guaranteed income, contact via WhatsApp for next steps and wiring details.",
]

def build_dataset():
    X = REAL_EXAMPLES * 50 + FAKE_EXAMPLES * 50
    y = [0] * (len(REAL_EXAMPLES) * 50) + [1] * (len(FAKE_EXAMPLES) * 50)
    return X, y

def train():
    X, y = build_dataset()
    vec = TfidfVectorizer(ngram_range=(1,2), max_features=2000)
    clf = LogisticRegression(max_iter=500)
    pipeline = make_pipeline(vec, clf)
    pipeline.fit(X, y)
    # save vectorizer and model separately for compatibility
    joblib.dump(pipeline.named_steps['tfidfvectorizer'], MODEL_DIR / 'vectorizer.joblib')
    joblib.dump(pipeline.named_steps['logisticregression'], MODEL_DIR / 'model.joblib')
    print('Saved model to', MODEL_DIR)

if __name__ == '__main__':
    train()
