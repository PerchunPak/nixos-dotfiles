---
name: okane
description: Read and change the user's personal finances in Okane (https://okane.throughere.com) with the okane command-line tool. Use when the user asks about their spending, income, balances, accounts, transactions, categories, rules, exchange rates or bank statements, or wants to categorise, rename, hide, add or import transactions in Okane.
---

# Okane

Okane is the user's personal finance website at https://okane.throughere.com. This skill reaches it through `okane.mjs`, a command-line client in this skill's `scripts/` folder. It signs in as the user, decrypts their data on this machine when encryption is on, and changes data through the same commands as the website.

Run it with Node 20 or newer (or Bun):

```sh
node <this skill's folder>/scripts/okane.mjs <command> [options]
```

Below, `okane` stands for that whole command.

## Signing in

Check first with `okane status`.

If it says "Not logged in" or that the sign-in expired, run `okane login`. It prints a link and a code, opens the browser when it can, and waits up to 10 minutes. Run it in the background (or ask the user to run it, in Claude Code with `!`), give the user the link and the code, and ask them to allow it on that page. When they do, the command finishes with "Logged in". The user approves in their own browser, so neither you nor the terminal ever sees their password. Never ask for the password in the chat or put it in a command.

The login lasts 30 days and is listed in the user's Settings → Active sessions, where they can sign it out. `okane logout` signs it out from here. If the user turns encryption on or resets it later, run `okane login` again.

## How to work

- Always add `--json` when you read output yourself. Amounts are in the account's currency, negative is money out, and dates are in the user's time zone.
- Read before you change. Find ids with `okane tx --json` and names with `okane accounts`, `okane categories` and `okane rules`.
- For any change, run it with `--dry` first. Show the user what will change and wait for them to agree before running it without `--dry`. That applies especially to rules (`rules preview` shows which transactions match), bulk edits, imports and deletes.
- Deletes need `--yes`. Never add it unless the user asked for that delete.
- Categories must exist before they are used. Create one with `okane categories add <name> --group <group>` only if the user wants it.
- Edits keep the bank's original values, and `okane tx revert <id>` restores them.
- If a command fails because the data changed meanwhile, read again and retry once.
- Exit codes: 0 done, 1 error, 2 bad usage (the message says what to run), 3 an import needs an account (see below).

## Commands

Run `okane --help` for the full list with every option. The main ones:

| Task | Command |
| --- | --- |
| Overview of accounts and this month | `okane overview --json` |
| Accounts and balances | `okane accounts --json` |
| Find transactions | `okane tx --from 2026-11-01 --to 2026-11-30 --search coffee --category Groceries --account <account> --direction out --min 100 --limit 50 --json` |
| Uncategorised transactions | `okane tx --uncategorised --json` |
| One transaction with bank values | `okane tx show <id> --json` |
| Totals per group | `okane summary category --from 2026-01-01 --currency UAH --json` (`<by>`: month, year, weekday, day, category, categoryGroup, description, account, provider, mcc, currency) |
| Categorise or edit | `okane tx set <id> --category Groceries --description "Silpo" --note "..." --hidden yes` |
| Undo an edit | `okane tx revert <id>` |
| Add a cash transaction | `okane tx add --account Cash --amount -120.50 --date 2026-12-01 --description Market --category Groceries` |
| Categories | `okane categories`, `categories add/rename/move/delete` |
| Category groups | `okane groups`, `groups add/rename/delete` |
| Rules | `okane rules`, `rules preview --when "description contains silpo"`, `rules add --name Silpo --when "description contains silpo" --category Groceries`, `rules apply` |
| Exchange rates | `okane rates USD --date 2026-12-01 --amount 100 --json`, `okane rates refresh` |
| Banks and accounts | `okane connections`, `connections add <bank>`, `accounts add-cash <name> --currency UAH`, `accounts rename` |
| Import a bank statement | `okane import <file> --connection <connection> [--account <account> \| --new-account <name>]` |

`okane --help` also lists the rule fields and operators for `--when`.

## Importing statements

`okane import` reads statement files exported from the bank (Monobank CSV and others). Monobank exports don't say which card they come from. If the command exits with code 3, it prints the candidate accounts with how many of the file's transactions each already holds. Run it again with `--json` to get `{file, needsAccount, currency, suggested, candidates}`. Use `suggested` when there is one; otherwise ask the user which account it is, or whether to make a new one with `--new-account <name>`. Re-importing the same file is safe: rows that are already there are skipped.

## Privacy

This is the user's private financial data. Don't send it anywhere else, and quote only what the user needs.
