"""Read a single Commonwild export through Godot. No network or journal access."""
import argparse
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
NAMES = {
    "village.recall": "Find one completed chapter and its line.",
    "motif.trace": "Show the pitches and interval for a disclosed chapter.",
    "keepsake.draft": "Suggest a chapter for a person to review. Makes no edits.",
}
LIMIT = 8192
PROTOCOL = "2025-06-18"


def call(name, data, query=""):
    """Local API. Return an operation result or a dictionary with an error key."""
    if not isinstance(name, str) or name not in NAMES:
        return {"error": "unknown_operation"}
    if not isinstance(query, str) or len(query) > 160:
        return {"error": "invalid_query"}
    try:
        body = json.dumps(dict(name=name, data=data, query=query), allow_nan=False)
        if len(body) > LIMIT:
            return {"error": "too_large"}
        result = subprocess.run(
            ["godot", "--headless", "--no-header", "--path", str(ROOT),
             "--script", "res://prototype/read_packet.gd"],
            input=body + "\n", text=True, capture_output=True, timeout=10, check=True,
        )
        value = json.loads(result.stdout)
        if isinstance(value, dict):
            return value
    except (OSError, subprocess.SubprocessError, ValueError, TypeError, RecursionError):
        pass
    return {"error": "operation_failed"}


def tools():
    schema = {"type": "object", "additionalProperties": False, "properties": {
        "query": {"type": "string", "maxLength": 160,
                  "description": "English search words. Omit to use the selection."}}}
    return [{"name": key, "description": description, "inputSchema": schema,
             "annotations": {"readOnlyHint": True, "openWorldHint": False}}
            for key, description in NAMES.items()]


def dispatch(method, params, data, ready):
    if method == "ping":
        return {}
    if method == "initialize":
        return {"protocolVersion": PROTOCOL, "capabilities": {"tools": {}},
                "serverInfo": {"name": "commonwild-keepsake", "version": "1.0.0"}}
    if not ready:
        raise ValueError(-32002)
    if method == "tools/list":
        return {"tools": tools()}
    if method != "tools/call":
        raise ValueError(-32601)
    name = params.get("name")
    args = params.get("arguments", {})
    if (not isinstance(name, str) or name not in NAMES or not isinstance(args, dict)
            or args.keys() - {"query"} or not isinstance(args.get("query", ""), str)
            or len(args.get("query", "")) > 160):
        raise ValueError(-32602)
    value = call(name, data, **args)
    return {"content": [{"type": "text", "text": json.dumps(value)}],
            "structuredContent": value, "isError": "error" in value}


def serve(data):
    """Single stdio session pinned to the operator's copy for its entire life."""
    initialized = ready = False
    while True:
        line = sys.stdin.buffer.readline(LIMIT + 1)
        if not line:
            return
        reply = {"jsonrpc": "2.0", "id": None}
        try:
            if len(line) > LIMIT:
                while line and not line.endswith(b"\n"):
                    line = sys.stdin.buffer.readline(LIMIT + 1)
                raise ValueError(-32600)
            request = json.loads(line)
            if not isinstance(request, dict) or request.get("jsonrpc") != "2.0":
                raise ValueError(-32600)
            method = request.get("method")
            if not isinstance(method, str):
                raise ValueError(-32600)
            if "id" not in request:
                if method == "notifications/initialized" and initialized:
                    ready = True
                continue
            if type(request["id"]) not in (int, str):
                raise ValueError(-32600)
            reply["id"] = request["id"]
            params = request.get("params", {})
            if not isinstance(params, dict):
                raise ValueError(-32602)
            reply["result"] = dispatch(method, params, data, ready)
            if method == "initialize":
                initialized = True
        except (json.JSONDecodeError, UnicodeError, RecursionError):
            reply["error"] = {"code": -32700, "message": "Parse error"}
        except ValueError as error:
            code = error.args[0] if isinstance(error.args[0], int) else -32600
            reply["error"] = {"code": code, "message": "Unsupported or invalid request"}
        print(json.dumps(reply), flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("operation", choices=[*NAMES, "stdio"])
    parser.add_argument("packet", type=Path)
    parser.add_argument("--query", default="")
    args = parser.parse_args()
    try:
        with args.packet.open("rb") as stream:
            raw = stream.read(LIMIT + 1)
        if len(raw) > LIMIT:
            raise ValueError()
        data = json.loads(raw)
    except (OSError, ValueError, RecursionError):
        parser.error("Unreadable export or larger than 8 KiB")
    if args.operation == "stdio":
        if "error" in call("village.recall", data):
            parser.error("Check the export and Godot installation")
        serve(data)
        return
    result = call(args.operation, data, args.query)
    if "error" in result:
        parser.error(result["error"])
    print(json.dumps(result))


if __name__ == "__main__":
    main()
