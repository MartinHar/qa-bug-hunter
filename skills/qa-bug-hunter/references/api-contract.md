# API contract bugs

An API is a promise to its callers. Look for places where what it does differs from what it says. "Expected" comes from
the schema (OpenAPI, GraphQL, JSON Schema, protobuf), the docs, or a real client in the same codebase.

## What to check

- **Response shape:** a field missing, renamed, `null` where the schema says required, a number sent as text, a list
  that becomes an object when there is one item.
- **Status codes:** `200` with an error inside; `500` for bad input that should be `4xx`; `404` against `403` telling
  strangers which records exist.
- **Input:** a documented limit that isn't enforced; an undocumented one that is; unknown fields silently ignored.
- **Lists:** stable order across pages, nothing repeated or skipped when data changes, the last page, an empty page.
- **Repeats:** the same `PUT` or `DELETE` twice, a `POST` with the same idempotency key.
- **Compatibility:** a change that breaks existing clients: a removed field, a new required one, a new enum value the
  client can't read. Compare with the previous version of the schema in git.
- **Errors:** one format everywhere, and no stack trace or internal name leaking out.

## How to confirm

1. **Without a server first:** call the handler or serializer in a unit test and validate its real output against the
   schema, with a validator the project already has. Assert the specific field, not "matches the schema".
2. **Against a running API,** local or staging: start with `GET`s. Anything that writes needs the user's yes first.
3. **Schema-driven testing** (Schemathesis, Dredd, Pact) only if the project already uses it.

When schema and code disagree, check which one the clients rely on. If you can't tell, it's a *Question for the team*.
