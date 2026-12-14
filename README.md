# Kitty

> A **kitty** is the pot of money a group shares: a round of drinks, a trip, a flat's groceries.

Kitty is a shared-expenses ledger that lives in a Gno.land realm. A group opens a kitty, members log what they paid and who it was for, and the realm keeps the running balance and works out the **fewest payments** that settle everyone up. Members pay each other in GNOT through the realm (one creditor at a time, or everyone at once), or record a payment made in cash. Expenses can be commented on, acknowledged, disputed and corrected, all in the same append-only log. The whole thing is a gnoweb page with forms, buttons and charts, so anyone in the group can use and check it from a link.

The settle-up maths ships as a separate pure package, `p/<ns>/settle`, that any Gno project can import. Its `Minimal` returns the fewest possible payments (the proof is in [Fewest payments, exactly](#fewest-payments-exactly)), and `Groups` shows the independent groups behind that number.

## Try it now

| What | Link |
|---|---|
| Source | https://github.com/pextacy/kitty |
| Demo video | https://youtu.be/jlttMP-quGw |
| Mainnet | _deploying_ |
| Testnet (Onyx) | https://onyx.testnets.gno.land/r/g14gtf8hpxvcle0nz7eeed43vv3ejzmu66lvqw0l/kitty |
| Home | `<gnoweb>/r/<ns>/kitty` |
| Demo kitty | `<gnoweb>/r/<ns>/kitty:<id>` |
| Its history | `<gnoweb>/r/<ns>/kitty:<id>/history` |
| How its plan was found | `<gnoweb>/r/<ns>/kitty:<id>/explain` |
| What if di paid 30 for everyone? | `<gnoweb>/r/<ns>/kitty:<id>/whatif?amount=30&payer=di&split=all` |
| Its CSV / JSON | `<gnoweb>/r/<ns>/kitty:<id>/csv`, `<gnoweb>/r/<ns>/kitty:<id>/json` |
| A member's page | `<gnoweb>/r/<ns>/kitty:u/<addr>` |
| Calculator (no wallet) | `<gnoweb>/r/<ns>/kitty:split?paid=ada+18%2C+bo+8%2C+cy+3%2C+di+2%2C+eve+19` |
| Audit | `gnokey query vm/qeval -data "gno.land/r/<ns>/kitty.Audit(<id>)" -remote <rpc>` |
| Realm path | `gno.land/r/<ns>/kitty` |
| Package path | `gno.land/p/<ns>/settle` |

`<gnoweb>` is `https://gno.land` on mainnet and `https://onyx.testnets.gno.land` on testnet; `<ns>` is the deployer's address namespace. The demo kitty was made by `scripts/demo.sh` with four test accounts (ada, bo, cy, di) that belong to the author: it is a demo, not usage.

### For judges: 3-minute tour

1. **Calculator**, `:split?paid=ada 18, bo 8, cy 3, di 2, eve 19`. No wallet, no transaction. Notice the two columns at the bottom: Kitty settles in 3 payments, the usual greedy method needs 4, and the line under them names the two independent groups that make it possible. The balance chart is an SVG drawn by the realm.
2. **Demo kitty**, `:<id>`. Notice the "who pays whom" cards, each with a pay button (GNOT amount already attached), a "got it in cash" button and a nudge button, the line saying the plan is the fewest possible with links to the cash-friendly plan and to *How was this plan found?*, the balance chart, the spending-by-tag table with emoji, the add-expense form with "for whom" checkboxes, and the join form.
3. **What if**, `:<id>/whatif?amount=30&payer=di&split=all`. Balances now and after, and the new plan. Nothing is saved.
4. **History**, `:<id>/history`. Notice the voided expense struck through next to the void event and its reason, the GNOT settlement that says how much was refunded, and "seen by 1/4" on each expense. Click the settlement to reach its printable receipt.
5. **Data**, `:<id>/csv` and `:<id>/json`. The full log in ugnot, ready for a spreadsheet, and the balances and plan as JSON.
6. **A member**, `:u/<addr>` and `:<id>/m/ada`. Every kitty that address is in, then one member's balance over time.
7. **Audit**, the `vm/qeval` line above. It replays every event from scratch and returns `ok` when the result matches the balances on the page.

## What you can do

- **Try it without a wallet.** The home page has a split calculator: type `ada 84, bo 36.5, cy 20, di` and get each person's balance and the fewest payments. It is a results page, not a transaction. Each kitty also has a what-if page that previews an expense.
- **Open a kitty** from a form on the home page, or from a template (Trip, Flat share, Dinner, Event). Add friends by address, or share the link and let them **ask to join** from the kitty page; the creator or an admin approves or declines with a button. With open join on, they join at once.
- **Log an expense** from a form on the kitty page: amount, who paid (you or anyone), and tick who it was for. Typed splits go further: `ada*2,bo,cy` splits by weight (a couple counts double), `ada:10,bo:2.5` gives exact amounts, `ada:40%,bo:60%` percentages. Several payers, itemized receipts and a tip or tax (`84+10%`) work too.
- **See where the money went.** Start a note with a tag (`#food dinner`) and the page charts spending by tag, next to a balance chart of who is owed and who owes. The stats page adds a timeline, top payers and paid vs share; a budget shows progress against a target.
- **Settle up.** Every line of the plan has a **pay** button that opens a call form with the GNOT amount already attached, and a **got it in cash** button for the receiver. Someone with several payments can pay them all in one transaction. If you send more than you owe, the extra comes back in the same transaction.
- **Talk about it.** Comment on any entry, mark an expense as seen, or dispute it; nudge someone who owes you.
- **Fix mistakes in the open.** An expense or recorded payment can be voided within the void window (72 hours by default), and the person who logged an expense can correct it in one call; every entry stays in the history.
- **Close the kitty** once everyone is square. It turns read-only until the creator reopens it.
- **Take the data with you.** Every kitty exports its full log as CSV and its balances as JSON, `EventsSince` streams the log to indexers, and `Audit(id)` replays every event to check the balances on the page.

### Using it from the browser

The buttons and forms are gnoweb `<gno-button>` links and `<gno-form>` forms. A button does not send a payment by itself: it opens gnoweb's call form for the function, with the arguments (and, for pay buttons, the GNOT amount) already filled in. From there you either sign with a browser wallet such as Adena, connected to the same network as the page, or copy the `gnokey` command the form shows and run it.

Every write (opening a kitty, logging an expense, paying, voiding, commenting) is a transaction, so the signing account needs GNOT for the gas fee and for the storage deposit of the data it adds (see [Costs](#costs)). The calculator and the read-only pages (what-if, explain, stats and the rest) work with no wallet and no GNOT.

**GNOT settlement works on mainnet.** GNOT was transfer-locked when mainnet launched; the lock has since been lifted (`bank:p:restricted_denoms` is `[]` on gnoland-1, checked with a live `gnokey query params/bank:p:restricted_denoms` on 12 Dec 2026), so `Settle` and `SettleAll` forward GNOT there as on testnet.

## A night out, start to finish

Ada, Bo, Cy and Di go out on Friday.

1. **Ada signs:** opens a kitty and adds the others: `NewKitty("Friday night out", "ada", "g1…:bo,g1…:cy,g1…:di")` → kitty **#1**.
2. **Ada signs:** paid **84 GNOT** for dinner for everyone: `AddExpense(1, "84", "me", "all", "#food dinner at Mama's")`.
3. **Bo signs:** paid **36.5** for drinks for Ada, Bo and Cy (Di was driving): `AddExpense(1, "36.5", "me", "ada,bo,cy", "#drinks")`.
4. **Cy signs:** paid **20** for the taxi, 5 for Cy and 15 for Di: `AddExpense(1, "20", "me", "cy:5,di:15", "#transport taxi home")`.

(On the page these are one form: the "for whom" checkboxes start ticked.)

The page `/r/<ns>/kitty:1` now shows a balance chart and:

| Member | Paid | Share | Balance |
|---|---|---|---|
| ada | 84 | 33.166667 | +50.833333 (is owed) |
| bo | 36.5 | 33.166667 | +3.333333 (is owed) |
| cy | 20 | 38.166666 | −18.166666 (owes) |
| di | 0 | 36 | −36 (owes) |

and **who pays whom**, each with its buttons:

- di pays ada 36 GNOT `[di: pay 36 GNOT]` `[ada: got it in cash]`
- cy pays ada 14.833333 GNOT
- cy pays bo 3.333333 GNOT

*3 payments settle everything, the fewest possible.* Cy has two payments, so the page also offers a "cy: pay all 2 at once" button with both amounts attached (`SettleAll`). **Di signs** a `Settle` to Ada with 40 GNOT attached by mistake. The realm forwards 36 to Ada and returns 4 to Di in the same transaction. **Bo signs** a `RecordPayment` for the 3.333333 Cy paid in cash. When everyone has paid, the page says **All square**, and **Ada signs** `Close`.

## Fewest payments, exactly

Most settle-up apps use a greedy rule: match the biggest debtor with the biggest creditor, repeat. It never needs more than n−1 payments, but it is often not the fewest. Take five people with balances

```
a +8   e +9   b −2   c −7   d −8
```

Greedy pays d→e 8, c→a 7, b→a 1, b→e 1: **4 payments**. But {a, d} and {b, c, e} each sum to zero on their own, so d→a 8, c→e 7, b→e 2 settles everything in **3**. (These are the balances of the calculator example in the tour.)

If the people with non-zero balances can be split into k groups that each sum to zero, every group settles on its own with (size − 1) payments, so the total is **n − k**. No plan can do better: the payments of any plan form a graph whose connected components each sum to zero, and a component of m people needs at least m − 1 payments. So the fewest payments is n minus the **largest number of disjoint zero-sum groups**.

`settle.Minimal` finds that number with a dynamic programme over subsets (`best[S] = max over i in S of best[S∖i] + (sum(S) == 0)`), recovers the groups, and settles each group greedily. That is O(2ⁿ·n), exact up to 12 people with non-zero balances (`settle.ExactLimit`), past which it falls back to greedy (as it does if the positive balances add up past `int64`, far beyond any real amount). `settle.Groups` returns the groups themselves. The kitty page says when it beat the greedy plan:

> *3 payments settle everything, the fewest possible (the usual greedy method would need 4).*

and, when there are several groups, names them. The `:<id>/explain` page walks through the same four steps for the kitty's own balances.

The tests check `Minimal` against an independent brute force on random cases, that it finds cases where greedy is worse, and that `len(Minimal) == non-zero people − len(Groups)` on 40 random cases. On chain, the page plans exactly for up to 10 people with open balances, and shows the groups line only then. `Settle` with an empty `to` works out the plan inside the transaction, exactly, and only while at most 8 people are not square; with more, name who you pay (the pay buttons always do). `SettleAll` follows the exact plan up to 8 people not square and the greedy plan above that: the same total, but possibly split between other creditors than the page shows.

## Functions

All amounts are typed as GNOT (`12.5`) or ugnot (`12500000ugnot`); in a kitty with a custom unit (`SetUnit`) the same numbers count that unit. Members are named by nickname or address. Only `Settle` and `SettleAll` accept attached coins; every other function aborts if coins are sent. Unless noted, a function works only on an open (not closed) kitty, and "member" means a current member (not one who left).

**Kitties and members**

| Function | Who | What it does |
|---|---|---|
| `NewKitty(name, myNickname, members)` | anyone | Opens a kitty, returns its ID. `members`: `g1addr:nickname,…` (optional); they show as *invited* until they `Confirm`. |
| `RequestJoin(id, nickname)` / `CancelRequest(id)` | anyone | Ask to join a kitty (up to 20 open requests per kitty), or withdraw your request. With open join on, `RequestJoin` adds you at once. A member who left can ask to come back and keeps their nickname; that always needs approval, open join or not. |
| `Approve(id, who)` / `Decline(id, who)` | creator, admins | Answer a join request. `who` is the nickname asked for, or the address. |
| `AddMember(id, member, nickname)` | creator, admins | Adds a member directly (or back, after `Leave`). New members start at zero and show as *invited*. |
| `RemoveMember(id, member)` | creator | Only before any money has moved (no expense, settlement, payment or void yet). The removal is logged as its own event. |
| `Leave(id)` | member, not the creator | Only with a balance of exactly zero; your open disputes are dropped. Works on a closed kitty too. You stay in the history and on the balance table (*left*), but drop out of `all` splits, the forms and the plan, and nobody can charge you. Your default weight is reset. |
| `Confirm(id)` | invited member | Accepts a membership someone else added you to: clears the *invited* badge. Until you confirm or do anything else in the kitty, you can void any expense that charges you, however old, since anyone can list any address in a kitty. That ends for good once you confirm or act, even if you leave and are added again. Works on a closed kitty too. |
| `SetNickname(id, nickname)` | member | 1–20 characters of `a-z 0-9 - _`, starting with a letter, stored lowercase, not starting with `g1`, `all-` or `everyone-` (those read as split keywords), and not `me`, `all` or `everyone`. Unique in the kitty, including nicknames asked for in pending join requests. Empty clears it. |
| `Close(id)` / `Reopen(id)` | creator | Close once every balance is zero. A closed kitty accepts no expenses, payments, voids, comments, settings, nickname or member changes and no new join requests. Members can still confirm or leave, and pending requests can still be declined or cancelled. |

**Expenses**

| Function | Who | What it does |
|---|---|---|
| `AddExpense(id, amount, payer, splitAmong, note)` | member | `amount` may add a tip or tax: `84+10%` (one decimal, up to 100%, rounded to the ugnot) or `84+5`. `payer` empty or `me` = you; `ada:50,bo:30` = several payers (amount may then be empty; if given it must match). `splitAmong`: `all` or `everyone` = every current member, by their default weight (`SetWeight`, 1 unless set); `all-bo` or `all except bo,cy` = everyone but them; `@flat` = a saved split; `ada,bo` = equally among them; `ada*2,bo` = by weight (1–100); `ada:10,bo:2.5` = exact amounts that must add up; `ada:40%,bo:60%` = percentages with at most one decimal, totalling 100%. Weights, amounts and percentages cannot be mixed. An empty `splitAmong` is an error, not "everyone". A leading `#tag` in the note groups spending. Returns the event ID. |
| `AddItems(id, payer, items, note)` | member | An itemized receipt as one expense: `pizza 12 ada,bo; wine 20 all; tip 5 all`, where each item's last part is any `splitAmong` form. Each member's share is the sum of their parts. Up to 20 items and 280 bytes. `payer` as in `AddExpense` (several payers must add up to the receipt). |
| `Correct(id, eventID, amount, payer, splitAmong, note)` | whoever logged the expense | Within the void window: voids the expense (reason `corrected`) and logs the new one in one call, linked both ways. Clears its disputes. Returns the new event ID. |
| `Repeat(id, eventID, note)` | member | Logs a copy of an expense (same payers, shares, items), authored by you and linked to the original. Empty `note` keeps the original's. Not for voided expenses. |
| `Void(id, eventID, reason)` | see text | Cancels an expense or recorded payment within the void window (72 hours unless the creator changed it with `SetVoidWindow`, never under 24). Allowed for the member who logged it, the creator, and, for an expense, any of its payers and anyone it charges. A member who was added by someone else and has neither confirmed nor acted yet can void an expense charging them at any time. Refused if it touches a member who left (they must rejoin first). The original stays in the history, struck through, and its disputes are cleared. |

**Settling up**

| Function | Who | What it does |
|---|---|---|
| `Settle(id, to)` + GNOT attached | member, direct user call | Forwards the GNOT to `to` (empty = your first creditor on the plan), up to what you owe them; any extra comes straight back. A partial payment must be at least 0.01 GNOT. GNOT kitties only. |
| `SettleAll(id)` + GNOT attached | member, direct user call | Pays your creditors along the plan, in its order, as far as the attached GNOT goes. Each payment is its own settlement event; what is left comes back (shown as the refund on the last payment). GNOT kitties only. Once the kitty is almost full (see Limits), it pays each creditor in full, in plan order, and stops at the first one the rest cannot cover. Returns how many payments were made. |
| `RecordPayment(id, from, amount, note)` | the receiver | Records a payment made outside the realm (cash, bank). Only the receiver can record it, so nobody can claim to have paid. A partial payment must be at least 0.01 GNOT. |
| `Nudge(id, who)` | a creditor of `who` | Reminds `who` to pay you. Logged and shown on their payment card. Once per pair every 24 hours. Returns the event ID. |

**Comments, acknowledgements, disputes**

| Function | Who | What it does |
|---|---|---|
| `Comment(id, eventID, text)` | member | A comment (up to 140 bytes) on any event, including another comment. Moves no money. Returns the event ID. |
| `Ack(id, eventID)` | a member the expense charges | "I saw it", once. Whoever logged the expense already counts as having seen it. |
| `Dispute(id, eventID, reason)` | a member the expense charges | Flags a live expense as wrong; a reason is required, one open dispute per member. Shown on the kitty page and in the history until withdrawn, voided or corrected, or until the disputer leaves. Up to 20 per member. Returns the event ID. |
| `Resolve(id, eventID)` | the disputer | Withdraws your open dispute on that expense. |

**Settings** (each change is logged and emits `SettingChanged`)

| Function | Who | What it does |
|---|---|---|
| `Rename(id, name)` | creator, admins | New name, same rules as `NewKitty`. |
| `SetDescription(id, text)` | creator, admins | A line shown under the title, up to 280 bytes. Empty clears it. |
| `SetBudget(id, amount)` | creator, admins | Planned spending, in the kitty's unit. The page shows a progress bar, a warning from 80% and a caution when over. Empty or `0` clears it. |
| `SetDueDate(id, date)` | creator, admins | Settle-by date, `YYYY-MM-DD` in UTC, not in the past. Payment cards show the days left, *due today* or **overdue**. Empty clears it. |
| `SetUnit(id, label)` | creator, admins | 1–10 letters or digits (`EUR`, `points`); `GNOT` (any case) or empty is the default. Only before any money is logged. A kitty in another unit cannot `Settle` or `SettleAll`: payments are recorded with `RecordPayment`. |
| `SetOpenJoin(id, on)` | creator, admins | When on, `RequestJoin` adds new people at once (a member who left still needs approval). |
| `SetAdmin(id, member, on)` | creator | Names or removes an admin (a member who has confirmed). Admins can add, approve and decline members and change the settings above; closing, reopening, removing members, naming admins and handing over the creator role stay with the creator. |
| `TransferCreator(id, to)` | creator | Hands the creator role to another member (who stops being an admin if they were one). Refused until they have confirmed their membership. |
| `SetVoidWindow(id, hours)` | creator | How long expenses and payments can be voided or corrected: 24 to 720 hours (default 72). It applies to old entries too, so once money is logged it can only be made longer. |
| `SetMaxExpense(id, amount)` | creator, admins | Caps a single expense (`200`), which catches a typo like 840 for 84. `0` or empty removes the cap. |
| `SetWeight(id, member, weight)` | creator, admins | A member's default weight in `all` splits (a couple counts 2). Splits that name people keep their own weights. |
| `SetHidden(id, on)` | creator, admins | Leaves the kitty out of the home page list and the name search. Its page and data stay public. |

**Write-offs, saved splits, recurring expenses**

| Function | Who | What it does |
|---|---|---|
| `Forgive(id, debtor, amount, note)` | a creditor of `debtor` | Writes off what `debtor` owes you, or part of it (empty `amount` = all). Logged as a payment you received, marked *forgiven*, and voidable like one. |
| `SavePreset(id, name, split)` | creator, admins | Saves a split under a name, so `@flat` can stand for `ada*2,bo,cy` in any `splitAmong`. An empty split deletes it. |
| `SetRecurring(id, eventID, days)` / `RunRecurring(id)` | whoever logged the expense, creator, admins / any member | Repeats an expense every `days` days (rent every 30); `0` stops it. `RunRecurring` logs one copy of each expense that is due, in the name of whoever set the schedule, and moves its date past today (missed periods are skipped, not caught up). A schedule that can no longer run (voided, over the expense cap, someone on it left) is dropped. |

Equal, weighted and percentage splits are exact to the ugnot: each share is rounded down and the leftover ugnot go to the largest remainders, ties to the earlier member in kitty order (not the order the names were typed).

**Realms as members.** Any address can be a member, including a realm's (a DAO, a treasury). A realm can call the functions above through `cross`, and it acts as itself. The exceptions are `Settle` and `SettleAll`, which accept only a direct user call because they read the coins the transaction sent. A realm that owes money pays with its own banker, and the creditor records it with `RecordPayment`.

### Reading the books

Read-only functions for `vm/qeval` and other realms. The examples are checked by `TestDemoScript` (`r/kitty/demo_test.gno`), which replays `scripts/demo.sh` call by call (three expenses, a voided expense, Di's 40 GNOT settlement, Bo's cash payment). The addresses are `testutils.TestAddress("ada")`, `("bo")`, `("cy")` and `("di")`; the test clock's block time is `1234567890`.

| Function | Returns | Example |
|---|---|---|
| `Balances(id)` | `address:ugnot` pairs, comma-separated, in member order. Positive is owed, negative owes. | `g1v9jxzh6lta047h6lta047h6lta047h6l6e3au6:14833333,g1vfh47h6lta047h6lta047h6lta047h6l6fvla6:0,g1vdu47h6lta047h6lta047h6lta047h6lpyh6he:-14833333,g1v3547h6lta047h6lta047h6lta047h6lp2qqws:0` |
| `Transfers(id)` | The plan the page shows, as `from>to:ugnot`, comma-separated, raw addresses. Empty when all square. | `g1vdu47h6lta047h6lta047h6lta047h6lpyh6he>g1v9jxzh6lta047h6lta047h6lta047h6l6e3au6:14833333` |
| `Audit(id)` | `ok`, or a description of the first mismatch (`mismatch for g1…: shown …, replay …`, `balances sum to …`, `spent mismatch: …`, `void mismatch: …`, `expense #n: paid … and shares …` when an expense's payers or shares do not add up to its amount). | `ok` |
| `KittyCount()` | Number of kitties. | `1` |
| `Exists(id)` | `bool` | `true` (and `false` for 99) |
| `Info(id)` | `name, creator, closed, members, events` (members who left are not counted) | `Friday night out g1v9jxzh6lta047h6lta047h6lta047h6l6e3au6 false 4 7` |
| `IsMember(id, addr)` | `bool` (`false` for a member who left) | `true` for cy |
| `BalanceOf(id, addr)` | `int64` ugnot | `-14833333` for cy |
| `KittiesOf(addr)` | `[]int`, oldest first, a copy | `[1]` for cy |
| `NextPayment(id, addr)` | `to address, amount int64`: the first payment on the page's plan | `g1v9jxzh6lta047h6lta047h6lta047h6l6e3au6 14833333` for cy |
| `Summary(id)` | One line of `key=value` fields, the name last and Go-quoted. `open` counts members not square, `payments` is the plan's length. `""` for an unknown kitty. | `id=1 status=open members=4 events=7 spent=140500000 unit=GNOT open=2 payments=1 name="Friday night out"` |
| `DebtsOf(addr)` | What `addr` owes across its open kitties, newest kitty first, following each page's plan: `id>to:ugnot`, comma-separated. Works out the plan for at most 20 kitties where it owes. | `1>g1v9jxzh6lta047h6lta047h6lta047h6l6e3au6:14833333` for cy |
| `EventsSince(id, after, max)` | Up to `max` events (1–100; anything else means 100) with an ID above `after`, oldest first, one per line: `<id> <kind> <unix> <author> <payer> <to> <amount> <target> <paid> <shares> <note>`. `paid` and `shares` are `addr:ugnot;…` lists for expenses, an empty field is `-`, the note is Go-quoted (`field=value` for settings). Poll with `after` = the last ID seen. | `EventsSince(1, 5, 2)`: `6 3 1234567890 g1v354…qqws g1v354…qqws g1v9jx…3au6 36000000 0 - - ""` and `7 4 1234567890 g1vfh4…vla6 g1vdu4…h6he g1vfh4…vla6 3333333 0 - - "cash at the bar"` (addresses shortened here) |
| `GlobalStats()` | `kitties, expenses int, spent, settled int64`: kitties opened, non-voided expenses, ugnot spent in GNOT kitties, ugnot forwarded by `Settle` / `SettleAll` | `1 3 140500000 36000000` |
| `Members(id)` / `PendingRequests(id)` | `address:nickname` pairs, comma-separated: current members in kitty order / open join requests, oldest first | |
| `PlanFor(id, addr)` | One member's part of the plan, `from>to:ugnot`: what they pay, then what they receive | |
| `ExpensesOf(id, addr, max)` | `[]int`: the newest non-voided expenses `addr` paid, newest first, `max` 1–100 | |
| `TagTotals(id)` | `tag:ugnot` pairs, largest first; untagged is `-` | |
| `Search(q, max)` | `[]int`: listed kitties whose name contains `q`, newest first, `max` 1–50 | |
| `EventJSON(id, n)` / `Settings(id)` | One event / the kitty's settings, as a JSON object | |
| `Presets(id)` / `Recurring(id)` | `name=split` items separated by `;` / `event:days:next` items | |
| `Badge(id)` | The kitty's status badge as markdown (an SVG image linked to the kitty: *closed*, *all square* or *N payment(s) left*), for another realm's `Render`. `""` for an unknown kitty. | |

`Balances`, `Transfers` and `Audit` abort on an unknown kitty ID. The typed getters in `api.gno` return zero values instead, so other realms can probe safely. None of them change state.

```sh
REALM=gno.land/r/<ns>/kitty
gnokey query vm/qeval -data "$REALM.Transfers(1)" -remote https://rpc.gno.land:443
gnokey query vm/qeval -data "$REALM.Audit(1)" -remote https://rpc.gno.land:443
gnokey query vm/qeval -data "$REALM.EventsSince(1, 0, 100)" -remote https://rpc.gno.land:443
```

gnokey prints the result on its `data:` line, as a Go value with its type.

### Events

Every state change emits a chain event. Attribute values are strings; amounts are in ugnot.

| Event | Attributes | Emitted by |
|---|---|---|
| `KittyCreated` | `id`, `creator`, `name` | `NewKitty` |
| `MemberAdded` | `id`, `member`, `nickname`, and `event` for later joins | `NewKitty` (once per initial member, no `event`), `AddMember`, `Approve`, `RequestJoin` with open join |
| `MemberRemoved` | `id`, `member`, `event` | `RemoveMember` |
| `MemberLeft` | `id`, `member`, `event` | `Leave` |
| `MemberConfirmed` | `id`, `member` | `Confirm`, and `SetNickname` by an invited member |
| `NicknameChanged` | `id`, `member`, `nickname` | `SetNickname` |
| `ExpenseAdded` | `id`, `event`, `payer`, `amount`, `author`, and `payers` (`addr:ugnot,…`) when several people paid | `AddExpense`, `AddItems`, `Correct`, `Repeat`, `RunRecurring` |
| `ExpenseCorrected` | `id`, `target` (old expense), `void`, `event` (new expense) | `Correct` |
| `ExpenseRepeated` | `id`, `source`, `event` | `Repeat` |
| `EventVoided` | `id`, `event`, `target`, `author`, `kind` (`expense` or `payment`), `amount` | `Void`, `Correct` |
| `Settled` | `id`, `from`, `to`, `amount`, `refund`, `event` | `Settle`, `SettleAll` (once per payment) |
| `SettledAll` | `id`, `from`, `payments`, `amount`, `refund` | `SettleAll` |
| `DebtForgiven` | `id`, `from` (debtor), `to`, `amount`, `event` | `Forgive` |
| `PaymentRecorded` | `id`, `from`, `to`, `amount`, `rounded` (`true` if snapped to the exact amount owed), `event` | `RecordPayment` |
| `CommentAdded`, `ExpenseDisputed`, `DisputeResolved`, `ExpenseAcknowledged` | `id`, `event`, `target`, `author` | `Comment`, `Dispute`, `Resolve`, `Ack` |
| `Nudged` | `id`, `event`, `from` (creditor), `to` (debtor) | `Nudge` |
| `SettingChanged` | `id`, `event`, `field`, `value`, `member`, `author` | the settings calls, `SavePreset`, `SetRecurring` |
| `JoinRequested` | `id`, `member`, `nickname` | `RequestJoin` |
| `JoinCancelled` | `id`, `member` | `CancelRequest` |
| `JoinDeclined` | `id`, `member` | `Decline` |
| `KittyClosed` | `id`, `event` | `Close` |
| `KittyReopened` | `id`, `event` | `Reopen` |
| `RecurringDropped` | `id`, `event` (the expense whose schedule was dropped) | `RunRecurring` |

`event` is the ID of the log entry the call appended. `SettingChanged`'s `field` is one of `name`, `description`, `budget`, `due`, `unit`, `openjoin`, `admin`, `creator`, `voidwindow`, `maxexpense`, `weight`, `hidden`, `preset`, `recurring`; `member` is set for `admin`, `creator` and `weight`.

Log entries have an `EventKind`: 1 expense, 2 void, 3 settled in GNOT, 4 payment recorded, 5 member joined, 6 closed, 7 reopened, 8 member removed, 9 comment, 10 dispute, 11 dispute withdrawn, 12 seen (ack), 13 nudge, 14 setting, 15 member left. These numbers are append-only: a new kind gets the next number, and existing numbers never change meaning.

### Pages

| Path | Shows |
|---|---|
| `/r/<ns>/kitty` | What Kitty is, the split calculator, a form to open a kitty and four templates, a kitty-name search, a *Find your kitties* address lookup, the latest activity across kitties, recent kitties, totals |
| `:split?paid=…` | The calculator's answer: balances, a balance chart and the fewest payments, side by side with greedy when greedy needs more, and the independent groups. No transaction |
| `:<id>` | Description, budget bar, disputed expenses, join requests with approve / decline buttons, who pays whom with pay / cash / nudge buttons, settle-by date, "pay all" buttons, the debt graph and groups line, balance chart and table, add-expense form, spending by tag, recent activity, the *Not in this kitty yet?* join form, manage links, gnokey commands |
| `:<id>/history[/<page>]` | Every log entry, newest first, 100 per page, with *seen by* and *disputed* badges |
| `:<id>/e/<n>` | One entry: shares, payers, items, surcharge, links to what it corrects or repeats, who saw it, disputes, comments, and buttons to void, correct, repeat, comment, ack and dispute |
| `:<id>/receipt/<n>` | A printable receipt for a GNOT settlement or recorded payment, with signer, block and chain ID |
| `:<id>/m/<nickname or address>` | One member: balance and next step, totals, a balance-over-time chart, the 50 newest money rows with a running balance |
| `:<id>/cash` (or `:<id>?round=1`) | The plan rounded to 0.5 of the unit, and the leftover crumbs |
| `:<id>/explain` | How the plan was found, step by step |
| `:<id>/whatif?amount=&payer=&split=` | Balances and plan as if that expense were added. Nothing is saved |
| `:<id>/stats` | Count, total, average, busiest day, paid vs share, top 5 payers, a spending timeline (per day up to 62 days, else per week or more, at most 120 columns), tags |
| `:<id>/tag/<tag>` | The 100 newest live expenses with that tag, with total, count, share of spending and average |
| `:<id>/summary` | A plain-text summary to paste into a group chat |
| `:<id>/json` | Balances, members and plan as JSON, amounts in ugnot |
| `:<id>/badge` | An SVG status badge and the markdown to embed it |
| `:<id>/csv[/<page>]` | The log as CSV (ugnot, no rounding), 100 entries per page |
| `:u/<address>[/<page>]` | The kitties an address is in (20 per page): total owed and owing (GNOT kitties only), the next step in each with a pay link |
| `:u?addr=<address>` | The same, from the home page's lookup form |
| `:find?q=<text>` | Kitties whose name contains the text (any case): the newest 500 kitties are searched, 20 results at most |
| `:stats` | Numbers across all kitties: kitties, people, expenses, GNOT spent and settled, the 5 biggest GNOT kitties among the newest 500, and the 10 most used tags in the last 50 events of the newest 30 kitties |

Forms use gnoweb's `<gno-form>`: ticked checkboxes are joined with commas, which is exactly the `splitAmong` format. Buttons are `<gno-button>` links to the prefilled call form, with the GNOT amount attached for payments. Charts are SVG, drawn by the realm and embedded as data images.

### With gnokey

The kitty page prints two of these commands, `AddExpense` and `Settle`, with its own kitty ID, chain ID and RPC filled in. The others are here.

```sh
REALM=gno.land/r/<ns>/kitty
NET="-chainid gnoland-1 -remote https://rpc.gno.land:443"   # testnet: -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443
GAS="-gas-fee 50000ugnot -gas-wanted 50000000"              # enough for every call but opening a big kitty; see Costs

# open a kitty
gnokey maketx call -pkgpath $REALM -func NewKitty -args "Friday night out" -args "ada" -args "g1…:bo,g1…:cy" $GAS -broadcast $NET YOUR_KEY

# log 84 GNOT you paid plus a 10% tip, split equally among everyone
gnokey maketx call -pkgpath $REALM -func AddExpense -args 1 -args "84+10%" -args me -args all -args "#food dinner" $GAS -broadcast $NET YOUR_KEY

# pay what you owe, in GNOT (empty 'to' = your first creditor)
gnokey maketx call -pkgpath $REALM -func Settle -args 1 -args "" -send 36000000ugnot $GAS -broadcast $NET YOUR_KEY

# pay everyone you owe in one transaction; the extra comes back
gnokey maketx call -pkgpath $REALM -func SettleAll -args 1 -send 20000000ugnot $GAS -broadcast $NET YOUR_KEY

# record 14.833333 GNOT cy gave you in cash
gnokey maketx call -pkgpath $REALM -func RecordPayment -args 1 -args cy -args 14.833333 -args "cash" $GAS -broadcast $NET YOUR_KEY

# check the books
gnokey query vm/qeval -data "$REALM.Audit(1)" -remote https://rpc.gno.land:443
```

## The settle package

`p/<ns>/settle` is pure (no state, no realm imports) and small enough to read in one sitting: `settle.gno` (types, greedy, Check), `exact.gno` (the subset search), `groups.gno`, `round.gno`, `debts.gno` (FromDebts), `plan.gno` (Net, PlanFor), `ledger.gno`, `split.gno`, `percent.gno`.

```go
import "gno.land/p/<ns>/settle"

// From net balances (positive = is owed, negative = owes; must sum to 0)
balances := []settle.Balance{
	{ID: "alice", Amount: 30},
	{ID: "bob", Amount: -10},
	{ID: "carol", Amount: -20},
}
ts, err := settle.Minimal(balances) // carol pays alice 20, bob pays alice 10

g, err := settle.Greedy(balances)       // the classic n−1 plan, for comparison
ts, err = settle.MinimalN(balances, 8)  // exact up to 8 people, greedy beyond (limit capped at settle.MaxExactLimit = 16)
err = settle.Check(balances, ts)        // nil if ts brings every balance to zero, else ErrPlanMismatch (or ErrOverflow)

// Why Minimal is shorter: the independent zero-sum groups it settles one by one
gs, err := settle.Groups(balances) // when exact, len(Minimal) == non-zero people − len(gs); one group when Minimal falls back to greedy

// Cash-friendly: every amount a multiple of unit, the leftovers reported as dust
plan, dust, err := settle.RoundPlan(ts, 100) // dust: sorted by ID, sums to 0, each |d| < unit; ErrBadUnit if unit < 1

// From a pile of IOUs to balances, and a plan seen per person
bs, err := settle.FromDebts([]settle.Transfer{{From: "bob", To: "alice", Amount: 10}}) // sorted by ID, zeros kept
netted, err := settle.Net(debts)          // a→b 10 and b→a 4 become a→b 6; never adds a new pair
pay, receive := settle.PlanFor(ts, "bob") // one person's part of a plan

// Or record debts and let the Ledger net them
l := settle.NewLedger()
err = l.Owe("bob", "alice", 10)
err = l.Paid("bob", "alice", 4) // bob paid 4 back
ts, err = l.Transfers()         // bob pays alice 6
// also l.Add(id, delta), l.Balance(id), l.Balances()

// Exact splits: nothing lost to rounding
parts, err := settle.SplitEqual(10, 3)                     // [4 3 3]
parts, err = settle.SplitWeighted(7, []int64{3, 1})        // [5 2], largest remainder; weights 1..settle.MaxWeight (1000)
parts, err = settle.SplitPercent(100, []int64{3334, 3333, 3333}) // [34 33 33]; basis points 0..10000, summing to 10000
```

All amounts are `int64` with overflow checks; there are no floats anywhere. Errors are the exported `Err*` values (`ErrUnbalanced`, `ErrOverflow`, `ErrEmptyID`, `ErrDuplicate`, `ErrNegative`, `ErrNoParts`, `ErrBadWeight`, `ErrWeightTooLarge`, `ErrPlanMismatch`, `ErrBadUnit`, `ErrBadPercent`). `SplitPercent` accepts totals up to `settle.MaxPercentTotal`. Results are deterministic: the same input in any order gives the same list, with ties broken by ID. `Minimal` and `MinimalN` sort their output (largest amount first, then by From, then by To); `Greedy` returns transfers in the order it chose them. The realm caps weights at 100; the package allows up to 1000. `example_test.gno` has runnable examples, and `gno test` checks their output.

## Design

- **Append-only log.** Each kitty keeps a log of events: expense, void, GNOT settlement, recorded payment, join, removal, leave, close, reopen, comment, dispute, dispute withdrawn, ack, nudge and setting change. Each has an author, block height and time. Everything is appended, never edited; a mistake is voided (or corrected, which is a void plus a new expense), and both entries stay visible. Nicknames, pending join requests and the *invited* flag are plain state, changed in place and announced with chain events but not logged, and initial members get no join entry.
- **Balances come only from events.** Each member's running total is updated as each event is appended, from that event alone. Comments, disputes, acks, nudges and settings move no money. `Audit(id)` replays the whole log from scratch and checks that it matches, that balances sum to zero, that every expense's payers and shares add up to its amount, that the spending total is right and that the void index matches the void events. The tests run `Audit` after every scenario.
- **Exact integer money.** Everything is ugnot (`int64`). Amount parsing rejects more than 6 decimals; single amounts are capped at 1e9 GNOT, so a kitty's sums can never overflow.
- **Deterministic remainders.** Equal, weighted and percentage splits use the largest-remainder method; ties go to the earlier member in kitty order, however the names were typed.
- **Near-constant cost per action.** Events and voids live in `avl.Tree`s, so an action's cost grows only with the tree depth. Pages show the latest 10 events and page the history and CSV 100 at a time; every loop on the newer pages is bounded (see [Limits](#limits)).
- **Safe GNOT handling.** `Settle` and `SettleAll` accept only direct user calls and only `ugnot`, check the coins actually arrived, cap each payment at the smaller of your debt and the receiver's credit, and refund the rest in the same transaction. The realm keeps no balance.
- **Escaped output.** Kitty names, descriptions, notes, comments, receipts and calculator, search and what-if input are markdown-escaped; form attributes are HTML-escaped; the JSON and summary pages escape backticks so text cannot break out of their code blocks; nicknames are restricted to `a-z 0-9 - _`.

### Components

```mermaid
flowchart LR
  user([Browser]) --> gnoweb[gnoweb]
  gnoweb -- "Render(path)" --> pages["render.gno: the router<br/>home.gno, kittypage.gno, history.gno, people.gno<br/>insight.gno, calculator.gno, export.gno<br/>stats.gno, charts.gno: SVG charts"]
  pages --> state["Kitty state<br/>Members with running Net<br/>events avl.Tree (the log)<br/>voids, social, disputes, nudges avl.Trees"]
  pages -- "MinimalN, Greedy, Groups, RoundPlan, SplitEqual" --> settle
  state -- "MinimalN, SplitWeighted" --> settle["p/settle<br/>Minimal: exact subset DP (exact.gno)<br/>Groups, RoundPlan, FromDebts, Net, PlanFor<br/>Greedy, Check<br/>Ledger<br/>SplitEqual, SplitWeighted, SplitPercent"]
  gnoweb -- "gno-button / gno-form" --> form["$help call form<br/>arguments and .send prefilled"]
  form --> signer["Wallet (e.g. Adena)<br/>or copied gnokey command"]
  signer -- "signed tx" --> funcs["expenses.gno: AddExpense, Correct, Void<br/>payments.gno: Settle, SettleAll, RecordPayment, Forgive<br/>members.gno: joins, Leave, Close<br/>social.gno: Comment, Dispute, Ack, Nudge<br/>settings.gno, recurring.gno"]
  funcs -- "append event, update Net" --> state
  reader(["vm/qeval or another realm"]) --> reads["Balances, Transfers, Audit,<br/>api.gno getters, Summary, DebtsOf,<br/>EventsSince, GlobalStats, Badge"]
  reads --> state
```

The realm does not use `Ledger`; it is there for other importers.

### Settle with overpayment

```mermaid
sequenceDiagram
  actor Di
  participant K as r/kitty Settle
  participant B as banker (realm send)
  actor Ada
  Di->>K: Settle(1, "ada"), 40 GNOT attached
  K->>K: direct user call? coins are ugnot? Di is a member? GNOT kitty?
  K->>K: limit = min(Di's debt, Ada's credit) = 36
  K->>K: amount = min(40, limit) = 36, refund = 4
  K->>B: check the realm holds the 40 sent
  K->>K: append KindSettle event (Amount 36, Refund 4), update both balances
  K->>B: SendCoins(realm → Ada, 36)
  B-->>Ada: 36 GNOT
  K->>B: SendCoins(realm → Di, 4)
  B-->>Di: 4 GNOT back
  K->>K: emit Settled(amount 36, refund 4)
```

All of it is one transaction: if any step fails, nothing is recorded and no coins move. `SettleAll` does the same for each creditor on the plan in turn, inside one transaction.

### Trust model

A kitty is for people who know each other. Any member can log an expense, and everything is attributed to the member who logged it, so a wrong entry is visible to the whole group. It can be voided by its author, the creator, any of its payers or anyone it charges, and anyone it charges can dispute it in the open. Only the creator and the admins the creator names can add or approve members and change settings (whoever logged an expense can also make it recurring); only the creator can remove members, close or reopen the kitty, name admins or hand over the role. Anyone can open a kitty listing any address, so a member who was added by someone else and has neither confirmed nor acted in it is not bound by its charges: they can void them at any time, then leave. Confirming, or any action of their own (an ack, a payment, an expense), accepts the kitty. A member who left cannot be charged, and a void that would move their balance is refused. Payments outside the realm can only be recorded by the person who received them. GNOT settlements are final and cannot be voided.

### Costs

**Fees.** The chain charges the whole `-gas-fee` you set, not gas used × price. The fee has to cover `-gas-wanted` at the chain's gas price, which on 14 Dec 2026 was 1 ugnot per 1,000 gas on both mainnet and testnet (`gnokey query auth/gasprice`). The commands in this README and on the kitty page use `-gas-fee 50000ugnot -gas-wanted 50000000`, so each call costs 0.05 GNOT. If the price goes up, gnokey answers `insufficient fees` and nothing is charged: raise `-gas-fee`. On top of the fee, the network locks a storage deposit for the bytes a call adds, at 100 ugnot per byte.

**Measured.** Real transactions on a local `gnodev` node built from the `chain/mainnet` branch, 14 Dec 2026, with the realm deployed by `scripts/deploy.sh`. Gas is the whole transaction as gnokey reports it (`GAS USED`), signature and storage included.

| Action | Gas used | Storage added | Deposit |
|---|---|---|---|
| `NewKitty`, 4 members | 18.0M | 12,376 B | 1.24 GNOT |
| `NewKitty`, 50 members | 93.0M | 188,459 B | 18.85 GNOT |
| `AddExpense`, split among 4 | 15.5M | 4,257 B | 0.43 GNOT |
| `AddExpense`, split among 3 of 4 | 16.8M | 4,990 B | 0.50 GNOT |
| `AddExpense`, split among 50 | 29.5M | 11,644 B | 1.16 GNOT |
| `Void` (an expense) | 16.4M | 4,863 B | 0.49 GNOT |
| `Settle` | 15.7M | 3,871 B | 0.39 GNOT |
| `RecordPayment` | 16.9M | 3,905 B | 0.39 GNOT |
| `Comment` | 16.1M | 6,037 B | 0.60 GNOT |

Opening a 50-member kitty needs more than the 50M in these commands: use `-gas-wanted 150000000 -gas-fee 150000ugnot`. A browser wallet estimates the gas itself.

**A full-size kitty.** A local node ran the worst case allowed: 50 members and 950 expenses, each split among all 50. Every page of it (the kitty page, history, CSV, stats, months, explain, what-if, member, tag, JSON and the rest) rendered within gnoweb's query gas limit, `Audit` returned `ok`, and money calls still fit in 50M gas (`RecordPayment` 28.7M, `Void` 36.1M).

### Limits

Per kitty: 50 members, 20 open join requests and 1,000 events. From event 950 on, the log takes only payments of a whole debt and the close: each such payment brings someone to zero, so the last 50 slots are always enough to square up 50 members and close, however the first 950 were used (the tests settle a 50-member kitty from 950 to exactly 1,000). Voids, partial payments and leaving stop there, since they could be repeated to use up the reserve; open a new kitty for the next trip. Comments, acks and nudges are capped at 300 per kitty and 50 per member, disputes at 20 per member, and settings changes at 200, except naming admins, handing over the creator role, the creator switching open join, and stopping a recurring expense, so no member can block the others or the creator.

| What | Limit |
|---|---|
| Kitty name / note, comment, dispute reason / description | 64 / 140 / 280 bytes |
| Weights / percentages | 1–100 / one decimal, totalling 100% |
| Surcharge | `+n%` from 0.1% to 100% (one decimal), or `+amount` |
| Itemized receipt (`AddItems`) | 20 items, 280 bytes |
| Custom unit | 1–10 letters or digits, fixed once money is logged |
| Void and correct window | 72 hours by default; the creator can set 24 to 720 (`SetVoidWindow`) |
| Partial payment (`Settle`, `SettleAll`, `RecordPayment`, `Forgive`) | at least 0.01 GNOT, unless it clears the whole debt |
| Nudges | one per debtor and creditor every 24 hours |
| Disputes | one open dispute per member per expense; the kitty page lists up to 10 disputed expenses |
| Calculator | 12 people |
| What-if page input | amount 40, payer 300, split 500 bytes |
| Tag page / member page | 100 newest expenses / 50 newest money rows |
| `EventsSince` / `DebtsOf` | 100 events per call / 20 kitties |
| One address's kitties (`u/` totals, `DebtsOf`) | the newest 100 |
| Search (`find?q=`) | query up to 64 bytes, newest 500 kitties, 20 results |
| Home activity feed | latest 10 expenses, settlements, payments, voids, joins and closes |

## Repository

```
p/settle/   settle.gno (types, Minimal, Greedy, Check), exact.gno (fewest payments), groups.gno,
            round.gno, debts.gno, plan.gno, ledger.gno, split.gno, percent.gno, tests and runnable examples
r/kitty/    kitty.gno       state, the event log, balances, Audit
            members.gno     AddMember, nicknames, join requests, Leave, Close
            expenses.gno    AddExpense, AddItems, Correct, Repeat, Void and split parsing
            payments.gno    Settle, SettleAll, RecordPayment, Forgive
            social.gno      comments, disputes, acks, nudges
            settings.gno    settings, admins, saved splits
            recurring.gno   recurring expenses
            api.gno         read-only functions for other realms and vm/qeval
            render.gno      the page router; home.gno, kittypage.gno, history.gno, people.gno,
                            insight.gno, calculator.gno, export.gno are the pages
            stats.gno, charts.gno (SVG charts), links.gno, util.gno, *_test.gno, z_events_filetest.gno
config/     paths.json (namespace, networks, deploy gas)
scripts/    deploy.sh, demo.sh
```

The source uses the placeholder paths `gno.land/p/kitty/settle` and `gno.land/r/kitty/kitty`; `scripts/deploy.sh` rewrites them to the deployer's address namespace.

## Run it locally

Needs Go and the Gno tools (`gno`, `gnodev`, `gnokey`) from [gnolang/gno](https://github.com/gnolang/gno).

```sh
gno test ./p/settle ./r/kitty      # unit tests, runnable examples and a filetest, incl. an optimality check and a full 1,000-event kitty
gnodev local                        # serves the workspace; open http://127.0.0.1:8888/r/kitty/kitty
```

Tests pass with both the current `gno` and the `chain/mainnet` branch that Gno.land mainnet runs.

## Deploy

1. Put your `g1…` address in `config/paths.json` → `namespace`.
2. `scripts/deploy.sh testnet <your gnokey key> --dry-run` (lint, tests, simulated upload of `p/settle`).
3. `scripts/deploy.sh testnet <your gnokey key>`, then the same with `mainnet`, using the same key. Mainnet asks you to type the namespace back first.

`deploy.sh` uploads with the gas and deposit limits in `config/paths.json` (`-gas-wanted 700000000`, `-gas-fee 700000ugnot`, up to 30 GNOT deposit per package). Measured with `deploy.sh dev` on a local `gnodev` node built from the `chain/mainnet` branch, 14 Dec 2026: `p/settle` used 80.4M gas and 46,801 bytes of storage (4.68 GNOT deposit); `r/kitty` used 548.9M gas and 211,383 bytes (21.14 GNOT deposit). The test files are uploaded too: they add gas but no storage. Mainnet allows 3,000M gas per block and 1 MB per transaction, so both fit. The two deposits and two 0.7 GNOT fees come to 27.2 GNOT: keep at least 29 GNOT on the deploy key.

## Demo script

`scripts/demo.sh <dev|testnet|mainnet> [realm path]` builds a real demo kitty on a deployed realm. The realm path is optional; it defaults to `gno.land/r/<namespace>/kitty` from `config/paths.json`.

It needs four gnokey keys named `ada`, `bo`, `cy` and `di`. Use `DEMO_KEYS="k1 k2 k3 k4"` for other names, in that order, and `GNOKEY_HOME` for another keybase. The script's own comment says about 2 GNOT per key covers fees and storage deposits. Di also needs the 40 GNOT the script sends from that key (4 come back). Each call uses `-gas-fee 50000ugnot -gas-wanted 50000000`. On mainnet the script asks you to type `yes` on the terminal first. It sends eight transactions, and any failed call stops it:

| # | Signs | Call |
|---|---|---|
| 1 | ada | `NewKitty("Friday night out", "ada", "<bo>:bo,<cy>:cy,<di>:di")` |
| 2 | ada | `AddExpense(id, 84, me, all, "#food dinner at Mama's")` |
| 3 | bo | `AddExpense(id, 36.5, me, "ada,bo,cy", "#drinks (di was driving)")` |
| 4 | cy | `AddExpense(id, 20, me, "cy:5,di:15", "#transport taxi home")` |
| 5 | di | `AddExpense(id, 10, me, all, "oops")` |
| 6 | di | `Void(id, <event of step 5>, "typo")`: shows struck through in the history |
| 7 | di | `Settle(id, ada)` with 40 GNOT attached: ada gets 36, di gets 4 back |
| 8 | bo | `RecordPayment(id, cy, 3.333333, "cash at the bar")` |

It then prints `Audit(id)` (expected `ok`) and the kitty's URL. It leaves one debt open on purpose: cy owes ada 14.833333 GNOT, so the pay, cash and nudge buttons can be shown live, and the kitty is not closed. Di's settlement is event 6, so its receipt is at `:<id>/receipt/6`.

Locally, with `gnodev`:

```sh
gnokey add ada   # and bo, cy, di
gnodev local -add-account <ada address>=100000000ugnot -add-account <bo address>=100000000ugnot \
             -add-account <cy address>=100000000ugnot -add-account <di address>=100000000ugnot
scripts/demo.sh dev gno.land/r/kitty/kitty    # in another terminal
```

`gnodev local` serves the realm at its placeholder path `gno.land/r/kitty/kitty`, on chain ID `dev` at `127.0.0.1:26657`, which is what `config/paths.json` lists for `dev`.

## Upgrades

Code on Gno.land cannot be changed after it is deployed, so a new release of the realm goes to a new path (`r/<ns>/kitty/v2`) and starts with no kitties, while the old one keeps working. `p/settle` is versioned the same way. Settled kitties can be closed on the old version and new trips opened on the new one.

## License

MIT. See [LICENSE](LICENSE).

## About

Built for the Gnome Tavern Hackathon on Gno.land. Kitty is an independent project and is not affiliated with or endorsed by Gno.land or NewTendermint.
