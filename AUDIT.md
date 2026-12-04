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

## The most severe flaw

Three sentences: which flaw, why it is the worst one, and how you fixed it.
