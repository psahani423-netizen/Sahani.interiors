# Sahani Interior Supabase setup

This repository's current `main` branch contains the public business website, not the Business Manager HTML app. The SQL in `supabase/SUPABASE_SETUP.sql` is a secure database foundation for the manager app; it does not by itself connect or deploy the app.

## Setup steps

1. Open the Supabase project `https://rpyplohiisnlbwzmcqpf.supabase.co` and use **SQL Editor → New query**.
2. Copy the full contents of `supabase/SUPABASE_SETUP.sql` from this branch, paste, and run it.
3. For each person, create an account under **Authentication → Users** using a password-based sign-in method supported by your project. Do not enable public sign-up for this workspace. Phone/password without OTP may require additional Supabase phone-provider configuration; do not assume phone number alone verifies identity.
4. In **Authentication → Users**, copy each approved user's UUID. As project owner, add the first owner and each staff member with a SQL query like:

```sql
insert into public.company_members (workspace_id, user_id, role)
values ('sahani-interior', 'PASTE-AUTH-USER-UUID-HERE', 'owner');
```

Use role `staff` for staff. Only trusted project admins should run this query; app users cannot add themselves.

## Important status

- This commit only creates the schema, approval list, row-level security policies, and realtime publication.
- It does **not** yet modify `ai_studio_code.html`, create user accounts, migrate existing device data, or activate app sync. The manager HTML was shared in chat but is not present in this repository; the repository's existing website files must not be overwritten as a substitute.
- The app still needs an integration change to load and save each collection in `app_records`, subscribe to realtime changes, and use authenticated Supabase sessions. Existing local data should be backed up before migration.
- Use only the Supabase publishable key in browser code. Never use a `service_role` or secret key in HTML, GitHub, or a phone.
- Keep regular JSON backups. Cloud sync is not the same as a backup.
