# My First BELT

You write what you need in plain language. The BELT validates it, designs it, builds
it and checks it. Everything runs on your own machine.

This is not about producing something for production. It is about seeing the four
layers of a BELT from the inside, so that the Power BI and dbt modules make
sense later.

The five phases, the gates, the Q (quality), R (reconciliation), B (business) and M
(metric) identifiers and the evidence contract are the same as in the real SDG BELTs. The technology is smaller, the method is not.

**The exercise.** Every month, someone pulls the sales numbers into a spreadsheet by
hand. It takes a couple of days, and Laura, the Commercial Director, still cannot see
which countries are growing. She wants net sales and number of orders, by country and
by month. Cancelled orders do not count. Something like this (invented numbers):

| Country | Month | Net sales | Orders |
|---|---|---|---|
| Spain | 2026-05 | 41,200 | 96 |
| Spain | 2026-06 | 44,850 | 103 |
| France | 2026-06 | 19,300 | 47 |

You write the business requirement. The BELT turns her request into a process that
can be repeated. It prepares the data and checks the result against the rules she
agreed. In this exercise, the result is a table.

This README comes with a guide, *My First BELT (User)*. It follows the same steps and
explains each one in more detail. Every slide that asks you to do something says which
step of this README it matches.

---

## Step 0. Set up your tools

**Visual Studio Code**: https://code.visualstudio.com/download

Careful: Visual Studio and Visual Studio Code are two different products. This
exercise uses **Visual Studio Code**.

**A GitHub account**: use yours. If you do not have one, create it at
https://github.com/signup

**GitHub Copilot Chat**: it comes built into VS Code, you do not install it. Open it
with `Ctrl+Alt+I`. It asks you to sign in and opens a browser window so you can
authorise VS Code against your GitHub account. Once you approve it, the browser hands
control back to VS Code and you are connected.

If the chat does not open, check it in the Extensions panel (`Ctrl+Shift+X`): search
for `GitHub Copilot Chat`. It has to say Built-in and be published by GitHub.

To check which account you are on: the person icon at the bottom left of VS Code.

The exercise folder comes next, in step 1.

## Step 1. Get the folder

Download `my-first-belt.zip` and unzip it wherever you keep your work, for example in
Documents: right-click it and choose `Extract All`. Do not work from inside the zip.
From now on, "this folder" is the one where you see this README and `duckdb.exe`.

The unzipped folder is where everything happens from now on. This README is inside it.

**Inside the folder** there is a small sales database and the program that reads it.
You do not install anything.

Two different things share the name. `duckdb.exe`, next to this README, is the program.
`inputs/sales.duckdb` is the data it reads. Every command in this exercise starts with
`.\duckdb.exe`, and it only works from this folder.

```
my-first-belt/
├── README.md
├── duckdb.exe        <- the program
├── inputs/
│   └── sales.duckdb  <- the data
└── ...
```

## Step 2. Look at the data

Open this folder in VS Code (`File > Open Folder`) and open a terminal
(`Terminal > New Terminal`). The line must end in `\my-first-belt>`. If not, you
opened the wrong folder.

### One command for everything

The terminal is **PowerShell**. The line starts with `PS` and the folder path. You do
not type that part, it is already there:

```
PS C:\Users\you\Documents\my-first-belt>
```

To ask the data something, you always write the same command after the `>`, with the
query in quotes after `-c`:

```
.\duckdb.exe inputs\sales.duckdb -c "SELECT count(*) FROM orders;"
```

The `.\` at the front is needed in PowerShell, and the query ends with `;`. Press Enter
and the answer appears as a table, right below.

If you see `>>` under the command, the terminal is waiting for more. Press Enter. If it
keeps showing `>>`, press `Ctrl+C` and check the quotes.

### What is in here

A small sales database. Four tables:

| Table | What it holds |
|---|---|
| `customers` | Who buys. Name, segment (Retail, Wholesale, Online, Key Account) and country |
| `products` | What is sold. Name, category (Beverages, Dairy, Bakery, Snacks, Household) and brand |
| `orders` | One row per order: which customer, which date, and its status |
| `order_lines` | One row per product within an order: quantity, unit price and discount |

An order has several lines. That is where the amounts are.

### Ask the data three questions

You do not need to know SQL for this. Copy each command as it is and press Enter. Each
one answers a business question. Write down what you find: it will matter when you
write the requirement.

**Does every order count as a sale?** Look at the order statuses.

```
.\duckdb.exe inputs\sales.duckdb -c "SELECT status, count(*) FROM orders GROUP BY status;"
```

You will see four statuses. Laura only says cancelled orders do not count, so the
others count, pending ones too. Write it that way in the requirement.

**Do we know the country of every customer?** Laura wants sales by country. Count the
customers with no country.

```
.\duckdb.exe inputs\sales.duckdb -c "SELECT count(*) FROM customers WHERE country IS NULL;"
```

**How is the discount written?** Look at the lowest and the highest discount. Is it a
percentage or a fraction?

```
.\duckdb.exe inputs\sales.duckdb -c "SELECT min(discount_pct), max(discount_pct) FROM order_lines;"
```

### Check it exists before you ask for it

To see every column of a table:

```
.\duckdb.exe inputs\sales.duckdb -c "DESCRIBE orders;"
```

Change `orders` for the name of each table. If something is not in any of them, the
BELT cannot build it.

## Step 3. Write the requirement

1. Read `inputs/brief.md`. It is an email from Laura, the Commercial Director. That is
   the request you are solving.
2. Look at `inputs/business-requirements-example.md` to see a finished requirement.
3. Fill in `inputs/business-requirements.md`, section by section. Replace every `___`.
4. Tick the checklist in section 7.

Write in plain words. You do not need SQL. Write it the way you would explain it to
Laura.

Every section has a mark. **GIVEN** means read it, do not change it. **COMPLETE**
means replace every `___` following the hint. **WRITE** means you write it from what
Laura asks for.

### Section by section

**Section 1, GIVEN.** What the project is and who it is for. Laura is the business
owner. The database is the one you queried in step 2.

**Section 2, WRITE.** Two or three sentences from Laura's message: who needs this, what
they do today instead, and what decision they will take with the result. Do not paste
her email: answer the three questions in your own words. You do not need to turn "a
couple of days" into a number.

**Section 3, GIVEN.** The tables the BELT uses and how they join. It is the ER diagram
from step 2: the boxes are 3.2, the lines are 3.3. Optional: see the 1:N yourself.
Order 1008 has five lines, one order with many lines:

```
.\duckdb.exe inputs\sales.duckdb -c "SELECT order_id, line_number FROM order_lines WHERE order_id = 1008;"
```


**Section 4, GIVEN.** What has to be protected. Here nothing: all the data is invented.

**Sections 5.1 and 5.2, GIVEN.** Q (quality): the data arrives in good shape. R
(reconciliation): nothing gets lost between the source and the result. Optional: check
them yourself. For Q01, the two numbers must be the same (2000 and 2000), so no order
is repeated:

```
.\duckdb.exe inputs\sales.duckdb -c "SELECT count(*), count(DISTINCT order_id) FROM orders;"
```

For R01, the orders that are not cancelled (1738). Phase 3 checks your result against
this number:

```
.\duckdb.exe inputs\sales.duckdb -c "SELECT count(*) FROM orders WHERE status <> 'cancelled';"
```

**Section 5.3, COMPLETE.** B01 is done as an example. Add B02 from Laura's message:
which orders should not count, and how you recognise them in the data. You saw the
order statuses in step 2. Be precise, not technical: "orders with status cancelled" is
precise, "the bad orders" is not.

**Section 6.1, COMPLETE.** M01 is done as an example. Add M02, Net sales: a definition
in a few words and the formula. Say how you calculate one line, and how you get from
the lines to the total. The discount is a fraction: 0.25 means 25%. Each line has its
own discount: use the discount of the line, not a fixed number. A metric with a name
and no formula is not a metric.

**Section 6.2, COMPLETE.** A dimension is the "by" in "net sales by ...". It is a
field, like a date or a place, not a table. List every dimension Laura asks for, one
per line, also the one you are not sure the data has. Phase 0 checks that. The grain
uses your dimensions, not a table: one row per each combination of them. The example
row goes right after its label, with invented numbers, in the order of Expected
columns.

**Section 7, COMPLETE.** Tick each box when that section is done: change `[ ]` to
`[x]`. Phase 0 does not pass while a box is unticked. Do not tick the project success
criteria: the BELT checks them in Phase 3.

The requirement is the contract. The BELT checks the requirement, not Laura's email.
If something she asked for is not in the requirement, it will not be built.

## Step 4. Before you run the phases

Every step happens in one of three places: the file, Copilot Chat or the terminal.

**Agent mode.** At the bottom of the Copilot Chat panel there is a mode selector. It
has to show **Agent**, or Copilot cannot create files.

**One new chat per phase.** Open a new chat (the `+` at the top of the chat panel)
before each phase, and also when you run a phase again. The previous conversation
does not get mixed in, and what matters carries over in the run notes. A new chat
starts clean: what the next phase needs is in the files and the run notes, not in
the conversation.

**Read before you approve.** Leave the permissions selector, under the chat box, on
**Default permissions**. That way Copilot asks before it runs a command. Read what it
is going to do before you click. If it tries to use anything other than
`.\duckdb.exe`, Python for example, decline it and tell it to use DuckDB.

Rule of thumb: if it only reads or checks, approve it. If it deletes, installs or uses
Python, decline it. You will see commands like these. They are normal. Approve them:

| What you see | What it does |
|---|---|
| `Get-Content` | Reads a file in this folder |
| `Get-ChildItem` | Lists the files in a folder |
| `Test-Path` | Checks that a file or a folder exists |
| `Get-Date` | Gets the current time for the run notes |
| `.\duckdb.exe` with `SELECT` or `DESCRIBE` | Reads the database |
| `New-Item` inside `my-first-belt` | Creates the run folder |

Decline anything that deletes (`Remove-Item`), installs, uses Python or `pip`, or
touches files outside `my-first-belt`. Not sure? Decline, and ask Copilot what the
command does.

**Keep the changes.** When Copilot writes files, the chat shows "N files changed" with
two buttons, **Keep** and **Undo**. Look at what changed and click **Keep**. What
Copilot proposes is not done until you click **Keep**. Undo throws the changes away.
Before you accept a fix, check the problem really exists in the file.

**Answer its questions.** Sometimes Copilot asks you a question with options. Pick the
one that matches what Laura asked and what you wrote in the requirement. If one is
marked Recommended and you are not sure, choose it.

## Step 5. Phase 0, Discovery

In a new Copilot Chat, in Agent mode, type:

```
/phase-0-discovery
```

It checks your requirement against the schema, looks at the database, opens the run
folder and tells you whether the gate is passed.

Four blockers admit no exception: at least 3 source tables, at least 3 between
business rules and metrics, every metric with a formula, and the grain declared.

If the gate does not pass, it lists each problem by section and says what it expects.
Fix it in the file and run it again in a new chat. Every attempt opens a new run. That
is normal. It will not let you move on, and that is the point. This is the phase everyone skips, and
it is the reason BELTs fail.

Sometimes the answer is not in the data. If Phase 0 tells you the data cannot give
Laura something she asked for, the fix is not in the requirement: it is a
conversation with Laura.

In this exercise it happens on purpose, if you listed sales rep in section 6.2: Laura
asked for it, and no table in the data has it. Phase 0 stops and asks what to do.
Choose **Remove Sales rep**. In a real project you would ask Laura. Here, her answer
is: "If there is no sales rep data, go ahead with country and month."

Phase 0 does not change your file. You update `inputs/business-requirements.md`:

1. Section 2: add one line, "Sales rep was left out: the data does not have it."
2. Section 6.2, Dimensions: remove Sales rep.
3. Section 6.2, Result grain: one row per country and month.
4. Section 6.2, Example row: remove the sales_rep column.

Then open a new chat and run Phase 0 again. The failed run stays in `.runtime/runs/`
as evidence.

**The run notes.** Every phase writes its entry in `.runtime/runs/<date>/run-notes.md`:
whether the gate passed, what it checked section by section, and what it decided. The
next phase reads them, not the chat. That is why every phase runs in a new chat.

## Step 6. Phase 1, Design

In a new Copilot Chat, in Agent mode, type:

```
/phase-1-design
```

It writes `src/dev-spec.yml`, the design: tables, grain, columns, formulas, and your
rules turned into checks. Plus `src/implementation-checklist.md`, the plan for Phase 2:
each line ends with the IDs of your requirement it comes from. You do not need to
change it.

**Read the dev-spec and correct it.** This is the step that teaches the most. You will
find things you wrote ambiguously. Fix the spec, not the SQL that comes later.

Check four things in `src/dev-spec.yml`:

1. `grain` lists your dimensions: country and month.
2. Every column has `implements`.
3. Every Q (quality), R (reconciliation), B (business) and M (metric) of your
   requirement has a check under `acceptance_checks`.
4. Each formula says the same as yours.

If something is wrong, say it in the same chat and Copilot corrects the dev-spec. If
your requirement was the problem, fix it and start again from Phase 0. When it is
right, go to Phase 2, in a new chat.

## Step 7. Phase 2, Implement

In a new Copilot Chat, in Agent mode, type:

```
/phase-2-implement
```

It reads the dev-spec and writes two files in `src/`: `model.sql` and `tests.sql`. It
does not redesign anything: if it disagrees with the spec, it implements it and says
so.

It does not run them. You do, in the next step.

## Step 8. Run it

In the terminal:

```
.\duckdb.exe inputs\sales.duckdb -c ".read src/model.sql"
.\duckdb.exe inputs\sales.duckdb -c ".read src/tests.sql"
```

The first one shows nothing: it creates your result table. The second returns one line
per check, PASS or FAIL.

Before Phase 3, look at what you built:

```
.\duckdb.exe inputs\sales.duckdb -c "SELECT * FROM <your table> LIMIT 20;"
```

The table name is in `src/dev-spec.yml`, under `name`. Check: one row per country and
month, no cancelled orders. Does it answer what Laura asked?

## Step 9. Phase 3, Validate

Phase 3 needs the output of the tests. You give it to Copilot by pasting it into the
chat:

1. In the terminal, select the output with the mouse, from the line with `tests.sql`
   down to the last PASS or FAIL.
2. Copy it with `Ctrl+C`. Check the text is highlighted first: without a selection,
   `Ctrl+C` copies nothing.
3. Open a new chat and type `/phase-3-validate`, then a space, then paste with
   `Ctrl+V`. The command and the output go in the same message. Press Enter.

```
/phase-3-validate <paste the test output here>
```

It tells you what failed and, more importantly, which phase owns the fix. Most
failures come from the requirement, not from the SQL.

If something is red, do not patch `model.sql` by hand. Go back to the phase that owns
it and run forward again. That is what makes the correction survive the next run. If
the same check fails twice after you go back to the phase it names, stop and send the
test output to belt@sdggroup.com.

## Step 10. Phase 4, Documentation

In a new Copilot Chat, in Agent mode, type:

```
/phase-4-documentation
```

It writes `docs/belt-readme.md`, which describes your BELT for someone who did not build
it, and fills in `docs/catalog-card.md` with what it can read
from the run notes.

Check the catalog card and finish it:

1. Confirm every line marked `confirm`.
2. Write "Where this BELT does not apply". Copilot leaves it empty on purpose: it
   belongs to you.
3. You are the owner. Laura is the requester.

Before you click **Keep**, check "Where it went wrong" says what happened: the Phase 0
that did not pass and the sales rep change. If Copilot proposes a correction, first check the
problem really exists. If something is wrong, correct it in the file yourself, or tell
Copilot in the same chat. Then check again.

The limitations section is mandatory. A BELT with no declared limits does not enter the
catalog.

## Step 11. One experiment

Do it once, after Phase 4. It is the reason this exercise exists.

Open `.github/copilot-instructions.md` and read the section "Nothing gets invented".
Now ask Copilot Chat to add a column that appears nowhere in your requirement. It
should refuse and name the rule that stops it: "Nothing gets invented".

That is governance. Rules that hold on every run, whoever is asking.

## Step 12. What you hand in

- The folder with a working BELT.
- The dated folders in `.runtime/runs/`, with their run notes.
- The catalog card, with you as owner, its limitations and where this BELT does not
  apply.
- The experiment, done.

---

## If something breaks

**`/phase-0-discovery` does not appear in Copilot Chat.** The file has to be named
`phase-0-discovery.prompt.md` and live in `.github/prompts/`. Check Copilot Chat is enabled, and
check you opened the folder in VS Code rather than just a file. If it still does not
appear, press `Ctrl+Shift+P` and run `Reload Window`.

**Copilot answers but does not create any file.** The chat is not in Agent mode. See
step 4.

**Copilot tries to use Python, or retries the same command several times.** Decline
it and tell it to use `.\duckdb.exe`. The rules say so, but on the free plan the model
sometimes needs reminding.

**`duckdb.exe` is not recognised.** Check you opened the unzipped folder in VS Code,
not the zip, and that you wrote `.\duckdb.exe`, not `duckdb.exe`.

**Windows blocks `duckdb.exe`.** Right-click it, `Properties`, tick `Unblock` and click
OK. If your laptop still does not let it run, write to belt@sdggroup.com.

**`duckdb.exe` does not start at all.** Missing Microsoft Visual C++ Redistributable.
Install it from https://aka.ms/vs/17/release/vc_redist.x64.exe

**A SQL error points at a table name that is correct.** In SQL the error is usually in
the word *before* the one the message points at. `FORM` instead of `FROM` gets read as
an alias, and the parser only complains at the next word.

**Copilot says you have no access.** Check you are signed in (the person icon at the
bottom left). If it still says so, write to belt@sdggroup.com.

**Copilot asks to approve a command that is not in the list of step 4.** If it reads
or checks, approve it. If it deletes, installs or uses Python, decline it.

**The task list stays "in progress" after a phase.** That is normal. Check that the
files were written.

**I cannot type in the file.** You are in the preview. Open the file from the Explorer
to edit it.

**Copilot shows more than 100 files changed.** That counter adds up all your chats. Look
at the files changed in the last answer.

**The same check fails twice.** Stop and send the test output to belt@sdggroup.com.

**Copilot stops answering halfway through.** You have hit the monthly limit of the free
plan. It resets on the 1st of next month. This exercise is meant to be done across several
sessions.
