# Database schema — the whole store in a folder

If this database ever needs to be handed over, rebuilt, or moved,
everything required is in this folder. A fresh Supabase project can
be stood up in an afternoon:

## What's here

- `01-migrations/` — every incremental migration, in filename order
  (these are copies of `supabase/migrations/`, the working set).
- `02-full-schema-snapshot.sql` — the COMPLETE current schema
  (149 tables, constraints, foreign keys, indexes, RLS policies)
  exported from the live database. This is the handover safety net:
  the original store was built before migrations were tracked, so
  the snapshot — not the migration list alone — is the full truth.

## Stand up a fresh database

1. Create a new Supabase project.
2. Open its SQL Editor and run `02-full-schema-snapshot.sql` once,
   top to bottom. (It expects a Supabase project, where the `auth`
   schema already exists.)
3. Then run any files in `01-migrations/` whose dates are NEWER
   than the snapshot's generation date (printed at the top of the
   snapshot file), in filename order.
4. Create the storage buckets the app uses: `design-files` (public).
5. Set the app's environment variables (see the repo `.env` list —
   Supabase URL/keys, tenant id, and the service keys, which the
   owner can also enter later on the admin Connections & Keys page).
6. Create the first admin user in Supabase Auth, then give them a
   staff seat: insert a `portal_users` row for their auth user id
   with the platform-admin role (the seeded admin in
   `supabase/seed` history is the worked example).

Regenerate the snapshot after any schema change:
`node ../tools/export-schema.js` (from the workspace tools folder,
using the project credentials file).

## Notes

- Schema only — no customer, order, or product data is in these
  files. Data moves separately (Supabase backup / CSV export).
- Row Level Security policies are included. The app reads most
  admin data with the service-role key after its own staff gate,
  exactly as documented in `src/lib/admin/gate.ts`.
