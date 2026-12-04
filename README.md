# Corinth SBA offline website

The site is a static Progressive Web App (PWA) intended for GitHub Pages. Drafts are saved to each device immediately and remain usable offline. Supabase provides the shared database and sign-in; responses sync when a signed-in device reconnects.

## Set up the shared database

1. Create a Supabase project and run `supabase-schema.sql` in its SQL Editor.
2. In Supabase Authentication, disable public sign-ups and create a password account for each approved user.
3. Add each approved account to the shared workspace by running this in the SQL Editor, replacing the email:

   ```sql
   insert into public.authorized_users (user_id)
   select id from auth.users where lower(email) = lower('approved@example.com')
   on conflict (user_id) do nothing;
   ```

4. Copy the project URL and its publishable/anon key into `supabase-config.js`. This browser key is public by design; never put a `service_role` or secret key in this website. The database row-level security policies restrict data to approved accounts.
5. Test sign-in and sync before entering real responses. All approved users share and can read, edit, and delete the same response collection.

Responses concern family and children. Keep sign-in limited to trusted project members and follow the school's consent, confidentiality, retention, and data-protection requirements. Local browser storage is not encrypted and is accessible to other users of that device.

## Publish on GitHub Pages

This folder is in Downloads, which may contain unrelated personal files. The included `.gitignore` deliberately allows only the website, schema, setup notes, and Pages workflow into Git. Do not force-add other Downloads files.

1. Create a dedicated GitHub repository for this project (or move these allow-listed files into a clean repository).
2. Push the files to the repository's `main` branch.
3. In repository **Settings → Pages**, choose **GitHub Actions** as the build and deployment source. The workflow publishes only the website files.
4. Open the Pages URL on Android or iOS while online and choose **Add to Home Screen** / **Install**. Open it once online before relying on offline access.

GitHub Pages serves the static website; Supabase is the separate database/auth provider. Each device keeps its own offline copy until it next syncs. Avoid editing the same form simultaneously on multiple devices; when edits overlap, the most recently timestamped version wins.
