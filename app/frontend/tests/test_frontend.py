import os
import sys
import asyncio

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))

import httpx  # noqa: E402
import main  # noqa: E402
from fastapi.testclient import TestClient  # noqa: E402

client = TestClient(main.app)


def fake_backend(monkeypatch, status=200, body=b"[]", headers=None, calls=None):
    async def fake(method, path, **kwargs):
        if calls is not None:
            calls.append((method, path, kwargs))
        return httpx.Response(status, content=body, headers=headers or {})

    monkeypatch.setattr(main, "call_backend", fake)


def test_index_serves_the_page_and_never_exposes_the_secret():
    res = client.get("/")
    assert res.status_code == 200
    assert "Acortador de enlaces" in res.text
    assert main.SHARED_SECRET not in res.text


def test_health_does_not_need_the_backend():
    assert client.get("/health").status_code == 200


def test_list_links_is_relayed(monkeypatch):
    calls = []
    fake_backend(monkeypatch, body=b'[{"code":"abc"}]', calls=calls)
    res = client.get("/api/links")
    assert res.status_code == 200
    assert res.json() == [{"code": "abc"}]
    assert calls[0][:2] == ("GET", "/links")


def test_create_link_forwards_the_body(monkeypatch):
    calls = []
    fake_backend(monkeypatch, status=201, body=b'{"code":"abc","url":"https://x.com"}', calls=calls)
    res = client.post("/api/links", json={"url": "https://x.com"})
    assert res.status_code == 201
    assert calls[0][0] == "POST"
    assert b"https://x.com" in calls[0][2]["content"]


def test_redirect_is_relayed(monkeypatch):
    fake_backend(monkeypatch, status=302, body=b"", headers={"location": "https://example.com"})
    res = client.get("/abc", follow_redirects=False)
    assert res.status_code == 302
    assert res.headers["location"] == "https://example.com"


def test_unreachable_backend_gives_502(monkeypatch):
    async def down(method, path, **kwargs):
        return None

    monkeypatch.setattr(main, "call_backend", down)
    assert client.get("/api/links").status_code == 502


def test_backend_request_includes_identity_and_shared_secret(monkeypatch):
    captured = {}

    class FakeAsyncClient:
        def __init__(self, **kwargs):
            pass

        async def __aenter__(self):
            return self

        async def __aexit__(self, exc_type, exc, tb):
            return False

        async def request(self, method, url, **kwargs):
            captured.update(kwargs)
            return httpx.Response(200, content=b"[]")

    monkeypatch.setattr(main, "get_backend_identity_token", lambda: "test-identity-token")
    monkeypatch.setattr(main, "BACKEND_URL", "https://backend.test")
    monkeypatch.setattr(main.httpx, "AsyncClient", FakeAsyncClient)

    response = asyncio.run(main.call_backend("GET", "/links"))

    assert response.status_code == 200
    assert captured["headers"]["authorization"] == "Bearer " + "test-identity-token"
    assert captured["headers"]["x-shared-secret"] == main.SHARED_SECRET


def test_local_backend_request_does_not_fetch_identity_token(monkeypatch):
    captured = {}

    class FakeAsyncClient:
        def __init__(self, **kwargs):
            pass

        async def __aenter__(self):
            return self

        async def __aexit__(self, exc_type, exc, tb):
            return False

        async def request(self, method, url, **kwargs):
            captured.update(kwargs)
            return httpx.Response(200, content=b"[]")

    monkeypatch.setattr(
        main,
        "get_backend_identity_token",
        lambda: (_ for _ in ()).throw(AssertionError("identity token should not be fetched locally")),
    )
    monkeypatch.setattr(main, "BACKEND_URL", "http://backend.test")
    monkeypatch.setattr(main.httpx, "AsyncClient", FakeAsyncClient)

    response = asyncio.run(main.call_backend("GET", "/links"))

    assert response.status_code == 200
    assert "authorization" not in captured["headers"]
