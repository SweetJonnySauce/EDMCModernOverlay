from types import SimpleNamespace

import pytest

from overlay_plugin import overlay_watchdog


@pytest.mark.parametrize("stop_during_cooldown", [False, True])
def test_watchdog_limits_launches_and_respects_shutdown(monkeypatch, tmp_path, stop_during_cooldown):
    now = 0.0
    launches = []
    waits = []
    messages = []
    watchdog = overlay_watchdog.OverlayWatchdog(["overlay"], tmp_path, messages.append)
    monkeypatch.setattr(overlay_watchdog, "time", SimpleNamespace(monotonic=lambda: now))

    def launch():
        launches.append(now)
        if len(launches) >= 5:
            watchdog._stop_event.set()

    def simulate_exit(interval):
        nonlocal now
        # The first three clients last ten seconds each. The fourth exits immediately.
        if len(launches) <= 3:
            now += 10.0

    def wait(delay):
        nonlocal now
        waits.append(delay)
        assert len(waits) <= 2
        if stop_during_cooldown:
            watchdog._stop_event.set()
            return True
        now += delay
        return False

    monkeypatch.setattr(watchdog, "_spawn_overlay", launch)
    monkeypatch.setattr(watchdog, "_wait_for_exit", simulate_exit)
    monkeypatch.setattr(watchdog._stop_event, "wait", wait)
    watchdog._run()

    if stop_during_cooldown:
        assert launches == [0, 10, 20]
        assert waits == [30]
    else:
        assert launches == [0, 10, 20, 60, 70]
        assert waits == [30, 10]
    assert len(messages) == len(waits)
    assert all(f"{delay:.1f}s" in message for delay, message in zip(waits, messages))
