# 1-4: 안 물은 영역('미실시')은 점수에 넣지 않는다. 모델 없이 실행된다: python -m pytest tests
from serve import assess

FINE, NOT_ASKED = {"judgment": "문제없음"}, {"judgment": "미실시"}


def _compute(**logic):
    return assess.compute([], logic, [], [])


def test_not_asked_area_does_not_change_overall_risk():
    result, _, incomplete = _compute(depression=FINE, health=FINE, anxiety=NOT_ASKED, cognitive=NOT_ASKED)
    assert result["overall_risk"] == 1.0 and result["risk_level"] == "OBSERVE"
    assert incomplete == []
    assert result["evidence"]["judgments"]["cognitive"] == "미실시"


def test_not_asked_area_does_not_hide_a_problem():
    result, _, _ = _compute(depression={"judgment": "문제있음"}, health=FINE, anxiety=NOT_ASKED, cognitive=NOT_ASKED)
    assert result["overall_risk"] == 3.5


def test_missing_area_is_incomplete_and_not_scored():
    result, _, incomplete = _compute(depression=FINE, anxiety=NOT_ASKED, cognitive=NOT_ASKED)
    assert incomplete == ["신체건강"] and result["overall_risk"] == 1.0


def test_nothing_measured_keeps_middle_score():
    result, _, incomplete = _compute()
    assert result["overall_risk"] == 5.0 and len(incomplete) == 4


def test_emergency_is_high_even_when_nothing_was_asked():
    result, _, _ = assess.compute([], {}, [{"type": "suicide"}], [])
    assert result["risk_level"] == "HIGH"
