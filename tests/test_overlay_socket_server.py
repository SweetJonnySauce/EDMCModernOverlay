import asyncio
import json
import socket
import threading
from contextlib import ExitStack, contextmanager
from unittest.mock import AsyncMock, Mock

import pytest

from overlay_plugin.overlay_socket_server import SocketBroadcaster


@contextmanager
def connected(server):
    with socket.create_connection((server.host, server.port), timeout=2) as client:
        with client.makefile("rb") as stream:
            # An echoed message confirms that the server has registered the client.
            client.sendall(b'{"ready": true}\n')
            assert json.loads(stream.readline()) == {"ready": True}
            yield stream


@pytest.fixture
def server():
    broadcaster = SocketBroadcaster(ingest_callback=lambda message: message)
    assert broadcaster.start()
    try:
        yield broadcaster
    finally:
        broadcaster.stop()


@pytest.mark.parametrize("count", [1, 3])
def test_stop_releases_idle_clients_and_is_repeatable(server, count):
    worker = server._thread
    with ExitStack() as stack:
        streams = [stack.enter_context(connected(server)) for _ in range(count)]
        server.stop()
        assert not worker.is_alive()
        server.stop()
        for stream in streams:
            try:
                assert stream.readline() == b""
            except ConnectionResetError:
                pass  # An aborted connection can report either EOF or reset.


def test_restart_after_blocked_handler_exits(server):
    entered = threading.Event()
    release = threading.Event()

    def block(message):
        entered.set()
        release.wait(5)
        return None

    worker = server._thread
    server.ingest_callback = block
    with socket.create_connection((server.host, server.port), timeout=2) as client:
        try:
            client.sendall(b'{}\n')
            assert entered.wait(2)
            server.stop()
            assert worker.is_alive()
            assert not server.start()
        finally:
            release.set()
            worker.join(timeout=2)
    assert not worker.is_alive()
    assert server._thread is None
    assert server._loop is None
    server.ingest_callback = lambda message: message
    assert server.start()
    with connected(server) as stream:
        server.publish({"after": True})
        assert json.loads(stream.readline()) == {"after": True}


def test_client_disconnect_keeps_other_client_receiving(server):
    disconnected = threading.Event()
    server.log_debug = lambda msg: disconnected.set() if "Client disconnected" in msg else None
    with connected(server) as remaining:
        with connected(server):
            pass
        assert disconnected.wait(2)
        server.publish({"value": 42})
        assert json.loads(remaining.readline()) == {"value": 42}


def test_normal_eof_closes_writer_gracefully():
    reader = Mock(readline=AsyncMock(return_value=b""))
    writer = Mock(wait_closed=AsyncMock())
    asyncio.run(SocketBroadcaster()._handle_client(reader, writer))
    writer.close.assert_called_once()
    writer.wait_closed.assert_awaited_once()
    writer.transport.abort.assert_not_called()
