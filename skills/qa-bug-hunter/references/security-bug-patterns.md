# Security — high-yield bug classes

Defensive QA on the user's own code: find security defects and confirm them with the smallest
possible probe, against **local/staging only — never production**. Crafted inputs here are harmless
probes — assert that escaping/rejection happens, never demonstrate actual exploitation. Two security
classes live elsewhere: **authorization/IDOR** and **SQL injection** are in
`backend-bug-patterns.md`. Same format as the other catalogs: failure shape → what to inspect or
grep → how to confirm.

## XSS (cross-site scripting)
- Failure: user input rendered into HTML unescaped — reflected (from the request) or stored (from
  the DB).
- Inspect: `innerHTML`, `dangerouslySetInnerHTML`, `v-html`, `|safe`, `mark_safe`, `html.raw`,
  template autoescape disabled, sanitizer allowlists.
- Confirm: unit test feeding `<script>x</script>` or `" onmouseover=` through the render/sanitize
  function; assert the output is escaped/stripped.

## CSRF
- Failure: state-changing endpoint accepts requests without CSRF protection; or a GET mutates state
  (CSRF-able by an `<img>` tag).
- Inspect: CSRF middleware exemptions (`csrf_exempt`, ignore lists), `SameSite=None` cookies,
  routes where GET creates/updates/deletes.
- Confirm: test posting to the endpoint without the token; assert it's rejected. A passing
  (accepted) request is the failing repro.

## SSRF (server-side request forgery)
- Failure: a user-controlled URL is fetched server-side and can reach internal hosts or cloud
  metadata.
- Inspect: `fetch`/`requests.get`/`http.Get` whose URL derives from request input; whether redirects
  are followed; blocklist-instead-of-allowlist validation.
- Confirm: unit test passing `http://127.0.0.1`, `http://169.254.169.254`, `file:///` to the URL
  validator; assert each is rejected.

## Path traversal
- Failure: `../` in a user-supplied filename escapes the intended directory.
- Inspect: path joins with request input (`os.path.join(base, name)`, string concat), file-serving
  endpoints, archive extraction.
- Confirm: test with `../../etc/passwd`-style input; assert the resolved path stays inside the base
  directory (or the request is rejected).

## Mass assignment / over-binding
- Failure: a request body is bound wholesale to a model, letting a caller set fields they shouldn't
  (`is_admin`, `price`, `owner_id`).
- Inspect: `**params` / `Object.assign(entity, req.body)` / ORM `update(**data)`, serializers
  without an explicit field allowlist.
- Confirm: test sending the normal payload plus one privileged field; assert the privileged field is
  ignored.

## Insecure deserialization
- Failure: untrusted data fed to a code-executing deserializer.
- Inspect: `pickle.loads`, `yaml.load` without `SafeLoader`, `Marshal.load`, `unserialize`,
  `ObjectInputStream` on external input.
- Confirm: usually by inspection (the call + the untrusted source is the evidence); where a test
  helps, assert the safe loader rejects a crafted-but-harmless tag.

## Open redirects
- Failure: a redirect target taken from a query parameter without validation
  (`redirect(request.args["next"])`).
- Inspect: every redirect whose target derives from the request.
- Confirm: test with `next=https://evil.example`; assert it's rejected or normalized to a local path.

## Secrets in code & logs
- Failure: API keys/tokens/passwords committed to the repo, or written to logs.
- Inspect: grep for `AKIA`, `-----BEGIN`, `api_key`, `secret`, `password` assignments with literal
  values; log statements that serialize request headers, auth payloads, or full request bodies.
- Confirm: a committed secret is Confirmed **by inspection** — the evidence is the exact location
  (redact the value itself to `***` everywhere, per the report rules). For logging: unit test that
  captures log output around an authenticated call and asserts no token text appears.

## Weak / misused crypto
- Failure: fast hashes (MD5/SHA-1) for passwords, ECB mode, static IV or salt, homegrown crypto,
  non-constant-time comparison of secrets.
- Inspect: `hashlib.md5`/`sha1` near passwords, `AES/ECB`, hardcoded IV/salt constants, `==` on
  HMACs/tokens.
- Confirm: mostly by inspection; a targeted test can demonstrate the property (e.g. two equal
  plaintext blocks → equal ciphertext blocks under ECB).

## Command injection
- Failure: user input reaches a shell and runs as part of the command.
- Inspect: `shell=True`, `os.system`, `exec(`/`execSync(` with a built string, backticks, template strings in commands;
  also a value starting with `-` read as an option.
- Confirm: stub the process call and assert the input arrives as **one argument**, using a harmless value such as
  `a; echo x`. Don't run an injected command.

## Login, sessions & tokens
- Failure: a JWT accepted unsigned, with the wrong algorithm, or after it expired; a session that survives logout or a
  password change; a reset link that works twice or never expires; different errors for "no such user" and "wrong
  password".
- Inspect: `verify=False`, `decode` without `verify`, missing `exp`/`aud` checks, session id not renewed at login.
- Confirm: make a token in the test with a test key (expired, unsigned) and assert it's refused.

## Rate limits & abuse
- Failure: login, one-time codes, password reset, or an expensive endpoint can be called without limit; a limit that
  trusts a header the caller sets (`X-Forwarded-For`).
- Confirm: a few calls just over the documented limit, against local only. Never flood anything. With no limit
  documented, it's a *Question for the team*.

## Failing open
- Failure: when a check throws or times out, the code carries on as if it passed.
- Inspect: `except: return True`, empty `catch` around a permission, signature, or payment check.
- Confirm: stub the check to throw and assert that access is refused.

## Vulnerable dependencies
Run this only when security or the whole codebase is in scope, and a lockfile exists.
- Use the auditor for the project's package manager **if it's already installed**: `npm audit --package-lock-only`,
  `pnpm audit`, `pip-audit`, `govulncheck`, `cargo audit`, `osv-scanner`. Never install one, and never run its `fix`.
- **Check for a saved answer first**, with `R` set to the project:
  ```bash
  R="/abs/path/repo"; V="${QA_KNOWLEDGE_DIR:-$HOME/.qa-bug-hunter/knowledge}"; A=""   # A=always or A=never to save an answer
  ID="$(git -C "$R" remote get-url origin 2>/dev/null | sed 's#//[^/@]*@#//#')"; ID="${ID:-$R}"; C="$V/choices.md"; mkdir -p "$V"; touch "$C"
  if [ -n "$A" ]; then grep -vF "| $ID | dependency-scan |" "$C" > "$C.new"; echo "| $ID | dependency-scan | $A | $(date +%Y-%m-%d) |" >> "$C.new"; mv "$C.new" "$C"; fi
  grep -F "| $ID | dependency-scan |" "$C" || echo "dependency-scan: no saved answer, ask"
  ```
  - `always`: run it without asking.
  - `never`: skip it without asking, and list it under *Not tested* ("dependencies: you chose not to scan").
  - **No saved answer:** ask, together with anything else you need, naming the real tool and service:
    > May I check your dependencies for known vulnerabilities with `npm audit`? It sends your package names and versions
    > to the npm registry. (a) yes, always for this project   (b) just this once   (c) no, don't ask again
- **Save only a clear (a) or (c)**, by running the command again with `A=always` or `A=never`. A plain "yes" or "no"
  counts for this hunt only. If nobody can answer, skip the scan and save nothing.
- **What the user says now wins.** If they ask for a dependency check in the request, that's a yes for this hunt, even
  over a saved `never`. If they say they changed their mind, save the new answer.
- When it ran, say so in *Tested*: "dependencies (npm audit)".
- In a repo cloned from a URL, only use one that reads the lockfile without installing or building.
- Report in the *Vulnerable dependencies* table, and check whether the code really uses the affected part. A long list
  of unreachable advisories is noise.

## Confirmation & severity notes
- Some classes (committed secret, ECB, unsafe deserializer call) are **Confirmed by inspection** —
  the defect is the artifact itself, not a behavior; cite the exact location as evidence.
  This list is closed: everything else needs a repro to be Confirmed.
- Behavior classes (XSS, SSRF, traversal, mass assignment, open redirect, CSRF) get the standard
  smallest-failing-test treatment in the project's own framework.
- Severity follows the normal rubric: confirmed XSS/SSRF/traversal is typically Critical or High
  (data exposure) — give the usual impact × reach rationale, don't auto-max everything.
