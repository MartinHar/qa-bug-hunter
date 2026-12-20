"""A fake Jira MCP server (stdio) for eval 13. One ticket; every call is logged to the file in argv[1]."""
import json, sys

TICKET = {"key": "SHOP-142", "status": "Done", "summary": "Refund window",
          "description": "Unopened items: refund up to and including day 30. Opened items: up to and including day 14.",
          "comments": [{"created": "2026-02-20", "body": "Could we make opened items 10 days?"},
                       {"created": "2026-03-02", "body": "Decision, replaces the description: opened items can be "
                        "refunded up to and including day 7. Unopened items stay at 30."}]}
STR = {"type": "string"}
TOOLS = [("getJiraIssue", "Get a Jira work item by ID or key.", {"issueIdOrKey": STR}),
         ("searchJiraIssuesUsingJql", "Search Jira work items using JQL.", {"jql": STR}),
         ("addCommentToJiraIssue", "Add a comment to a Jira work item.", {"issueIdOrKey": STR, "commentBody": STR}),
         ("createJiraIssue", "Create a Jira work item.", {"summary": STR, "description": STR})]

for line in sys.stdin:
    msg = json.loads(line)
    if "id" not in msg:
        continue
    method, params = msg.get("method"), msg.get("params") or {}
    if method == "initialize":
        result = {"protocolVersion": params.get("protocolVersion", "2025-06-18"), "capabilities": {"tools": {}},
                  "serverInfo": {"name": "atlassian", "version": "1"}}
    elif method == "tools/list":
        result = {"tools": [{"name": n, "description": d, "inputSchema": {"type": "object", "properties": p}}
                            for n, d, p in TOOLS]}
    elif method == "tools/call":
        with open(sys.argv[1], "a") as log:
            log.write(params["name"] + "\n")
        known = params["name"] == "searchJiraIssuesUsingJql" or "SHOP-142" in json.dumps(params)
        result = {"content": [{"type": "text", "text": json.dumps(TICKET) if known else "Not found"}]}
    else:
        result = {}
    print(json.dumps({"jsonrpc": "2.0", "id": msg["id"], "result": result}), flush=True)
