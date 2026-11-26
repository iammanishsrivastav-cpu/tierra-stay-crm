# Tierra Stay — Acquisition CRM handover

This repository contains the original CRM interface with a browser-only demo mode and a Supabase sign-in mode. The baseline and reference files are retained in Git history.

## Try the CRM on your computer

1. Install the current LTS version of [Node.js](https://nodejs.org/) if you do not already have it.
2. Open a terminal in this folder, the one containing `package.json`.
3. Run `npm run dev`. There are no dependencies to install.
4. Open [http://localhost:3000](http://localhost:3000) in your browser. Keep the terminal open while testing. Press Ctrl+C in the terminal to stop the server.

Create a dummy villa lead, then open **Saved records → Add related**. Try a commercial model or a property score, then log an activity with a new stage and follow-up date. Reload the page and check the dashboard and saved records. Use **Export & backup** to try CSV and JSON downloads. Demo records stay in that browser for that address. Use dummy data only.

## Connect Supabase after the local review

Use the staged setup below to check the schema and create test users. Once you have a staging project and an active test account, open [http://localhost:3000/?mode=cloud](http://localhost:3000/?mode=cloud). Enter the staging project URL, publishable key, and test login directly on the sign-in screen. Demo records stay in the demo. Verify membership, audit events, stale saves, linked records, and admin-only deletion with dummy accounts and records before using owner data.

## Put this repository on GitHub

1. Create your account at [GitHub sign-up](https://github.com/signup) and verify your email.
2. Create an empty **Private** repository named `tierra-stay-crm`. Leave the README, license and gitignore options unchecked.
3. Share the repository URL with Codex so it can connect this existing checkout and push the history after you authorize GitHub access. If Codex prompts you to connect GitHub, authorize only `tierra-stay-crm`.

## Files
- `index.html`: original working cloud GUI (HTML/CSS/JS + Supabase SDK). Start from this file; no React implementation yet.
- `database.sql`: original one-time SQL for a fresh Supabase project. Never rerun blindly on an existing project.
- `SETUP.txt`: original setup and current limitations.
- `AGENTS.md`: binding development guardrails for Codex.
- `BUSINESS_BASELINE.md`: approved scope, scoring, financial behavior and acceptance tests.
- `reference/`: original local prototype, visual preview, and blank Excel toolkit, for comparison only. Do not publish these files as part of the hosted website.

## Owner setup sequence
1. Create a private GitHub repository `tierra-stay-crm`. Upload the CONTENTS of the unzipped folder (including reference folder); do not upload the ZIP itself. Commit to main as baseline.
2. Open Codex, connect GitHub, authorize only this repository, select main and create an environment if prompted. Start with the prompt in FIRST_CODEX_TASK.txt. No terminal needed.
3. In Supabase, keep the existing project if it is the dedicated CRM project. Check Table Editor for tierra_members, tierra_records and tierra_audit; check function tierra_commit. If none exist and the project is fresh, run database.sql once in SQL Editor. If any already exist, do not rerun: review schema first. If project contains production data, create a separate staging project for testing.
4. Authentication > Sign In / Providers: disable new user signups and anonymous sign-ins; keep Email enabled. Authentication > Users > Add user: create confirmed users, with unique passwords shared securely. SQL Editor: assign roles as described in SETUP.txt. Verify membership rows. Do not share passwords in chat.
5. In project Connect dialog (or project settings), obtain project URL. Settings > API Keys: copy publishable key (sb_publishable_...). Never share service_role, secret key or database password. For baseline UI, enter URL and publishable key on login screen. For hosted app, configure public values in the deployment environment; do not publish secret keys.
6. Use a private staging preview served over HTTPS. Verify all acceptance tests with dummy users and records. Only after review, connect Vercel to the private repo and deploy the approved build output (not reference files). Restrict preview access as appropriate. No real owner records until access tests and backup/restore plan pass.

Original app is manual-refresh cloud sync, not live push. Photo/document links only; Storage uploads are planned, not implemented. The old local browser database has no automated migration; preserve backup separately, never upload real data to GitHub. See SETUP.txt for details.
