"""pytest-bdd: bind API scenarios in features/*.feature (UI scenarios omitted)."""
from __future__ import annotations

import json
from pathlib import Path

import pytest
from pytest_bdd import given, parsers, scenario, then, when

REPO_ROOT = Path(__file__).resolve().parents[2]
FEATURES = REPO_ROOT / "features"


@scenario(str(FEATURES / "health.feature"), "Health returns ok")
def test_gherkin_health_returns_ok():
    pass


@scenario(str(FEATURES / "todos.feature"), "List todos via API")
def test_gherkin_list_todos_via_api():
    pass


@scenario(str(FEATURES / "todos.feature"), "Create a todo via API")
def test_gherkin_create_todo_via_api():
    pass

pytestmark = pytest.mark.usefixtures("api_context")


@pytest.fixture
def api_context(client):
    return {"client": client, "response": None, "body": None}


@given("the backend is available")
def backend_available(api_context):
    r = api_context["client"].get("/health")
    assert r.status_code == 200


@when(parsers.parse('I GET "{path}"'))
def http_get(api_context, path):
    api_context["response"] = api_context["client"].get(path)
    api_context["body"] = api_context["response"].json()


@when(parsers.parse('I POST "{path}" with body:'))
def http_post(api_context, path, docstring):
    payload = json.loads(docstring)
    api_context["response"] = api_context["client"].post(path, json=payload)
    api_context["body"] = api_context["response"].json()


@then(parsers.parse("the response status is {status:d}"))
def response_status(api_context, status):
    assert api_context["response"].status_code == status


@then("the response body is:")
def response_body_exact(api_context, docstring):
    expected = json.loads(docstring)
    assert api_context["body"] == expected


@then("the response body is a JSON array of todos")
def response_todos_array(api_context):
    body = api_context["body"]
    assert isinstance(body, list)
    assert len(body) >= 1
    for todo in body:
        assert set(todo.keys()) >= {"id", "title", "completed", "created_at"}


@then("the todo has a server-generated id and created_at")
def todo_has_server_fields(api_context):
    todo = api_context["body"]
    assert todo.get("id")
    assert todo.get("created_at")


@then(parsers.parse('the todo title is "{title}"'))
def todo_title(api_context, title):
    assert api_context["body"]["title"] == title


@then(parsers.parse("the todo completed is {value}"))
def todo_completed(api_context, value):
    expected = value.lower() == "true"
    assert api_context["body"]["completed"] is expected