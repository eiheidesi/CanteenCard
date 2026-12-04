# Audit of CanteenCard

## Group

| Name | GitHub login |
|---|---|
| Ziqian YU | eiheidesi |
| Haitian Gao | raynegao |
| Yuchen YE | yycyycyycyycyyc |

## Findings

One row per flaw. Every row needs an attack that **you ran yourself** on your own laptop.

| # | Flaw | Where (file and function, or URL) | How to attack (exact steps or command) | What the attacker gets | Severity | Fixed? (commit) |
|---|---|---|---|---|---|---|
| example | Name of the flaw | `web/app.py`, function `...` | The command or the steps, so that someone else can repeat it | What you could read, change or run | Critical / High / Medium / Low | `abc1234` or "no" |
| 1 | Negative-amount transfer steals money | `web/app.py`, function `transfer()` (line 198) | Log in as alice, then `curl -b alice.jar -d "to=bob&amount=-10&message=test" http://localhost:8081/transfer` | alice 20.00 → 30.00, bob 12.50 → 2.50: the attacker takes 10.00 from any student without their consent | Critical | `12dadca` |
| 2 | Transfer without balance check creates money from nothing | `web/app.py`, function `transfer()` (line 198) | Log in as alice, then `curl -b alice.jar -d "to=bob&amount=1000&message=test" http://localhost:8081/transfer` | alice 20.00 → -980.00, bob 12.50 → 1012.50: unlimited money created from an empty account | Critical | `2ee1c1b` |
| 3 | Stored XSS via transfer message | `web/templates/wallet.html` line 31 (`{{ t.message\|safe }}`); message stored raw in `web/app.py`, `transfer()` line 204 | Log in as alice, transfer 0.01 to bob with message `<script>alert('XSS')</script>`, then open the wallet page | Arbitrary JavaScript runs in the victim's browser session (session hijack, actions as the victim) | High | `7922244` |
| 4 | CSRF on transfer (no token on any POST form) | `web/app.py` (no CSRF check anywhere); `web/templates/wallet.html` line 10 (transfer form) | Victim logged in as alice opens `prize.html`, an auto-submitting form POSTs to `http://localhost:8081/transfer` (to=mallory, amount=5); no click needed | alice 20.00 → 15.00, mallory 14.30 → 19.30: the attacker moves the victim's money by getting them to visit a page | High | `7922244` |
| 5 | Unsalted MD5 password hashes | `web/app.py`, function `hash_password()` (line 84) | Take any hash from `db/init.sql` and run an offline dictionary: `md5('alicepw') == 15da1f78ad7d474862865bab1aab4d51`, and the `<username>pw` pattern cracked 12/12 student passwords in seconds | Anyone who reads the database (or the seed file) recovers every plaintext password and logs in as any user, including admin | Critical | `32db9bc` |
| 6 | No rate limit on login | `web/app.py`, function `login()` (line 165) | `for i in $(seq 1 40); do curl -s -o /dev/null -X POST -d "username=alice&password=try$i" http://localhost:8081/login; done` — all 40 wrong guesses return 200 in 0.5 s with no lock-out, then `password=alicepw` logs in | Unlimited online guessing of any account's password | High | `afa3071` |
| 7 | Hardcoded session key forges any identity | `web/app.py`, `SECRET_KEY` default (line 29); `docker-compose.yml` injects `SECRET_KEY: dev-session-key` | With Flask and the public key, sign a cookie: `SecureCookieSessionInterface().get_signing_serializer(app).dumps({'user_id':1,'username':'admin','role':'admin'})`, then `curl -b session=<cookie> http://localhost:8081/admin` returns 200 | Full admin access without any password: the attacker becomes admin, cashier or any student by editing a cookie | Critical | `497dc79` |
| 8 | Hardcoded JWT secret signs fake tokens | `web/app.py`, `JWT_SECRET` default (line 28) | Forge an HS256 token with the public secret `supersecret` and payload `{"role":"cashier"}`, then `curl -X POST http://localhost:8081/api/topup -H "Authorization: Bearer <token>" -d '{"username":"alice","amount":500}'` — alice's balance went 20.00 → 520.00 | Any student mints a cashier token and tops up any card (infinite money); the same trick forges tokens for every API | Critical | `3993a1c` |
| 9 | JWTs never expire | `web/app.py`, `make_jwt()` / `verify_jwt()` (lines 103, 109) | Log in as alice, copy the token from the wallet page, `curl http://localhost:8081/logout`, then `curl -H "Authorization: Bearer <token>" http://localhost:8081/api/receipt/3` still returns 200 — the token has no `exp` and is valid forever | A stolen or leftover token works permanently; logging out does not revoke it | High | `5c0f323` |
| 10 | Receipt API has no owner check (IDOR) | `web/app.py`, function `api_receipt()` (line 261) | Log in as alice, then `curl -b alice.jar -H "Authorization: Bearer <token>" http://localhost:8081/api/receipt/1` returns bob → carol's transfer (amount 4.50, message) although alice is not involved | Any logged-in user reads any other user's receipts: amounts, messages and who paid whom | High | `7dd92a4` |

## The most severe flaw

The most severe flaw is the hardcoded session key (finding 7): `docker-compose.yml` ships `SECRET_KEY: dev-session-key`, so anyone who reads the public repository can sign a Flask session cookie and become admin without knowing a single password. It is the worst because it bypasses authentication entirely and unlocks every role, including the admin tools that run server commands, in one request. We fixed it by generating a random `SECRET_KEY` at startup whenever none is provided, and removing the hardcoded value from the Compose file.
