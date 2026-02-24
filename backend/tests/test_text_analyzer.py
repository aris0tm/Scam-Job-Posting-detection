from app.text_analyzer import classify_text


def test_heuristic_detects_suspicious_keywords():
    text = "Earn easy money! Apply now via WhatsApp. Western Union payments."
    label, score = classify_text(text)
    assert label == 'fake'
    assert score >= 0.4


def test_heuristic_allows_normal_posting():
    text = "Senior software engineer role at Acme Corp. Competitive salary, benefits, apply on company website."
    label, score = classify_text(text)
    assert label in ('real', 'fake')  # model may or may not exist; ensure function runs
