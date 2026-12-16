"""A live run never types the same text twice in one task (zhipu fork, 2026-12-16:
background mode typed 你好你好 when glm-4v-flash did not see its own typing)."""

import asyncio

from freefall.decide.fake import FakeDecider
from test_brain import _live


def _typed(backend):
    return "".join(e.text for e in backend.posted if e.kind == "unicode")


def _brain(scripts):
    return _live(scripts, decider=FakeDecider({"risk": 0, "step_done": 0.9}), early_done_threshold=None)


def test_the_same_text_is_typed_once_and_the_model_is_told():
    brain, provider, backend, _ = _brain(['type "你好"\n', 'type "你好"\n', 'done "typed"\n'])
    result = asyncio.run(brain.run("输入 你好"))
    assert result.status == "done"
    assert _typed(backend) == "你好"
    assert "already typed that exact text" in provider.calls[2]["messages"][1].content


def test_retyping_after_clearing_runs():
    brain, _, backend, _ = _brain(['type "你好"\n', 'press ctrl+a\npress backspace\ntype "你好"\n', 'done "ok"\n'])
    asyncio.run(brain.run("输入 你好"))
    assert _typed(backend) == "你好你好"


def test_different_text_still_runs():
    brain, _, backend, _ = _brain(['type "你好"\n', 'type "世界"\n', 'done "ok"\n'])
    asyncio.run(brain.run("输入 你好世界"))
    assert _typed(backend) == "你好世界"
