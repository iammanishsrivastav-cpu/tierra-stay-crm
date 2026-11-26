# Tierra Stay CRM Supabase plan

## Owner decisions

- Keep the workflow browser-based. Use GitHub and Codespaces for development and demo testing.
- Use individual email-and-password accounts. An executive must sign in before accessing business records or entering data.
- Manish Srivastava is the company-wide super admin. He can manage executive accounts and access company-wide CRM records.
- Executives are post-only and may not export records. They may never access another executive’s properties. The extent of read access to their own submissions is pending confirmation.
- Raise mistakes, conflicts and consequential risks with the owner before acting on them. Explain decisions in plain language.
- Plan first. The original cloud baseline grants active members shared visibility and must be updated and tested before using real records.

## Technology

- Current interface: existing HTML, CSS and JavaScript. Keep this for staging to isolate the access-control change. React, TypeScript and Tailwind remain the planned incremental migration.
- Supabase Auth: email/password, administrator-provisioned accounts, password recovery, public signup and anonymous sign-in disabled.
- Supabase PostgreSQL: active membership, property assignment, access policies, transactional saves, revision checks and audit events.
- Supabase JavaScript SDK: browser connection using the project URL and publishable key. Secret keys stay out of browser code and the repository.
- GitHub: one private source repository. Codespaces for browser testing. Vercel is the planned hosting target, pending rollout approval.

## Access model

| Account | Access |
| --- | --- |
| Executive | Create leads assigned to their account and submit related forms for those properties. No edits to submitted records, deletion, reassignment, or CSV/JSON export. Confirm whether to allow viewing submitted details or only minimal labels for choosing a property. |
| Manish Srivastava, super admin | View, edit, export, reassign, and delete company-wide records, with linked-record protections. Add executive accounts, reset access, deactivate, restore, and permanently remove executive accounts. Audit account and record changes. |
| Signed-out, inactive or nonmember account | No access to business data. |

Bind the super-admin role to Manish’s verified Supabase user ID during administrator setup. Protect account management with server-side role checks and require a trusted server endpoint for Supabase Auth admin operations. The browser uses the publishable key. Keep privileged credentials on the server. Prevent removal of the last super admin.

Assign a lead using the authenticated account ID. Linked records inherit its assignment. Keep the creator and updater for audit. An audited reassignment transfers the entire property. Deactivate an executive to block access immediately while preserving business records. Permanent removal requires checking or reassigning open properties and retaining audit attribution.

Use database rules to restrict reads and validate the executive’s scope inside the elevated save function. For a strict post-only experience, expose a minimal property picker and submission receipts and keep full records, bulk access, and export paths behind super-admin checks. If executives can view full individual records, they can copy visible information even when the CRM has no export feature. Decide separately whether Activity Log submissions may trigger an audited server-controlled stage/follow-up update or need super-admin review. Preserve the original SQL and use numbered migrations.

## Delivery order

1. Confirm executive read access and how Activity Log updates should work. Identify the intended Supabase project and determine whether it contains existing schema or data.
2. Prepare staging schema and access migrations. Seed dummy properties and provision two executive accounts and one admin.
3. Configure email/password and password reset for the staging browser URL. Connect the authenticated app and check sign-out, session expiry and account deactivation.
4. Test isolation through the browser and database interface. Verify executives can create and link only their own records and cannot edit submitted records, delete, reassign, or export. Verify super-admin provisioning, deactivation, removal, and export. Verify signed-out and inactive accounts have no access. Verify admin access, reassignment, audit, concurrent edits and all nine forms.
5. Review with the owner before any rollout. Record backup/recovery and a rollback plan. Plan any existing-record migration separately from demo data.

A single executive account cannot demonstrate isolation. Use two fake executive accounts in staging even while the team has one executive.
