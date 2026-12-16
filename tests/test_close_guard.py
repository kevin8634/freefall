"""zh fork, 2026-12-17: glm-4v-flash closed Notepad in background mode while only
asked to type. A live run does not close the window unless the task asks to."""

import asyncio

from freefall.decide.fake import FakeDecider
from test_brain import _live


def _brain(scripts):
    return _live(scripts, decider=FakeDecider({"risk": 0, "step_done": 0.9}), early_done_threshold=None)


def _kinds(backend):
    return [e.kind for e in backend.posted]


def test_alt_f4_is_skipped_and_the_model_is_told():
    brain, provider, backend, _ = _brain(["press alt+f4\n", 'done "ok"\n'])
    result = asyncio.run(brain.run("输入 你好"))
    assert result.status == "done"
    assert not any("f4" in str(e).lower() for e in backend.posted)
    assert "would close the window" in provider.calls[1]["messages"][1].content


def test_ctrl_w_is_skipped():
    brain, provider, backend, _ = _brain(["press ctrl+w\n", 'done "ok"\n'])
    asyncio.run(brain.run("输入 你好"))
    assert "would close the window" in provider.calls[1]["messages"][1].content


def test_closing_runs_when_the_task_asks():
    brain, provider, backend, _ = _brain(["press alt+f4\n", 'done "ok"\n'])
    asyncio.run(brain.run("关闭记事本"))
    assert "would close the window" not in provider.calls[1]["messages"][1].content


def test_a_click_on_the_title_bar_close_corner_is_skipped():
    from freefall.commands import Command
    from freefall.types import Frame

    brain, _, _, _ = _brain(['done "ok"\n'])
    brain.task = "输入 你好"
    f = Frame(jpeg=b"", width=1000, height=700, t=0.0)
    assert brain._closes_window(Command("click", {"x": 980, "y": 15}, "click 980 15"), f)
    assert not brain._closes_window(Command("click", {"x": 500, "y": 300}, "click 500 300"), f)
