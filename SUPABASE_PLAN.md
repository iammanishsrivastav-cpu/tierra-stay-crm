# Tierra Stay CRM Supabase plan

## Owner decisions

- Keep the workflow browser-based. Use GitHub and Codespaces for development and demo testing.
- Use individual email-and-password accounts. An executive must sign in before accessing business records or entering data.
- An executive may see only records for properties assigned to that executive. This applies to linked forms, dashboards, search, follow-ups and exports.
- Raise mistakes, conflicts and consequential risks with the owner before acting on them. Explain decisions in plain language.
- Plan first. The original cloud baseline grants active members shared visibility and must be updated and tested before using real records.

## Technology

- Current interface: existing HTML, CSS and JavaScript. Keep this for staging to isolate the access-control change. React, TypeScript and Tailwind remain the planned incremental migration.
- Supabase Auth: email/password, administrator-provisioned accounts, password recovery, public signup and anonymous sign-in disabled.
- Supabase PostgreSQL: active membership, property assignment, access policies, transactional saves, revision checks and audit events.
- Supabase JavaScript SDK: browser connection using the project URL and publishable key. Secret keys stay out of browser code and the repository.
- GitHub: one private source repository. Codespaces for browser testing. Vercel is the planned hosting target, pending rollout approval.

## Proposed access model

| Account | Access |
| --- | --- |
| Executive | Create leads assigned to that account, read and edit assigned properties and all related records, and export only those records. |
| CRM owner/admin | Recommended: company-wide visibility, editing, exports, reassignment, and admin-only deletion with linked-record protections. |
| Signed-out, inactive or unassigned account | No access to business data. |

Confirm owner/admin access and export rules before implementing. Establish property assignment on the lead using the authenticated account ID. Linked records inherit that assignment. Keep record creator and updater for audit. An approved, audited reassignment transfers the whole property and its history. The editable BD executive name does not control permissions.

Use PostgreSQL row-level security for reads. Check membership and assignment inside the existing transactional save function too, because it runs with elevated privileges. Enforce scope for reads, writes, links, deletes, exports, and dashboard totals. Preserve revision checks and record audit events. Preserve the original SQL and create numbered migrations. Review existing schema first and agree on assignments before migrating existing records.

## Delivery order

1. Confirm the proposed admin and export rules. Identify the intended Supabase project and determine whether it contains existing schema or data.
2. Prepare staging schema and access migrations. Seed dummy properties and provision two executive accounts and one admin.
3. Configure email/password and password reset for the staging browser URL. Connect the authenticated app and check sign-out, session expiry and account deactivation.
4. Test isolation through the browser and database interface. Verify each executive sees and edits only their own properties, cannot link to another executive's property, and receives only assigned records in search, totals and exports. Verify signed-out and inactive accounts have no access. Verify admin access, reassignment, audit, concurrent edits and all nine forms.
5. Review with the owner before any rollout. Record backup/recovery and a rollback plan. Plan any existing-record migration separately from demo data.

A single executive account cannot demonstrate isolation. Use two fake executive accounts in staging even while the team has one executive.
