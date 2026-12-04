# Corinth SBA offline website

The site is a static Progressive Web App (PWA) intended for GitHub Pages. Drafts are saved to each device immediately and remain usable offline. Supabase provides the shared database and sign-in; responses sync when a signed-in device reconnects.

## Set up the shared database

1. Create a Supabase project and run `supabase-schema.sql` in its SQL Editor.
2. In Supabase Authentication → URL Configuration, set the Site URL to the published GitHub Pages URL and add that same URL to the allowed Redirect URLs.
3. Keep public sign-ups disabled and invite each approved user from Supabase Authentication. Invitees can open the link on the published site to confirm their account, then sign in with their existing password.
4. Add each approved account to the shared workspace by running this in the SQL Editor, replacing the email:

   ```sql
   insert into public.authorized_users (user_id)
   select id from auth.users where lower(email) = lower('approved@example.com')
   on conflict (user_id) do nothing;
   ```

5. Copy the project URL and its publishable/anon key into `supabase-config.js`. This browser key is public by design; never put a `service_role` or secret key in this website. The database row-level security policies restrict data to approved accounts.
6. Test sign-in and sync before entering real responses. All approved users share and can read, edit, and delete the same response collection.

Responses concern family and children. Keep sign-in limited to trusted project members and follow the school's consent, confidentiality, retention, and data-protection requirements. Local browser storage is not encrypted and is accessible to other users of that device.

## Publish on GitHub Pages

The app is published from the public repository [Indy-Go/Social-Studies-SBA](https://github.com/Indy-Go/Social-Studies-SBA). Only the website, database schema, setup notes, and deployment workflow belong in that repository; do not upload other files from the Downloads folder.

1. In repository **Settings → Pages**, choose **GitHub Actions** as the build and deployment source.
2. The workflow publishes the website on pushes to `main`. GitHub Pages is not a database; shared sign-in and sync stay disabled until a Supabase project is configured above.
3. Open the Pages URL on Android or iOS while online and choose **Add to Home Screen** / **Install**. Open it once online before relying on offline access.

GitHub Pages serves the static website; Supabase is the separate database/auth provider. Each device keeps its own offline copy until it next syncs. Avoid editing the same form simultaneously on multiple devices; when edits overlap, the most recently timestamped version wins.
