# Customer registration portal (GitHub Pages + Supabase)
1. supabase.com → new project (free). SQL Editor → run `supabase.sql`.
2. Authentication → Providers → Email: turn OFF "Allow new users to sign up". Add ONE admin user manually (Users → Add user).
3. Project Settings → API: copy URL + anon key into `config.js`.
4. Push this folder to a GitHub repo → Settings → Pages → deploy from `main` / root.
5. Admin: `https://<you>.github.io/<repo>/admin.html`. Create a customer, copy link, send it.
6. Expiry emails: repo Settings → Secrets → Actions, add SUPABASE_URL, SUPABASE_SERVICE_KEY (service_role, never put in code), SMTP_USER (Gmail), SMTP_PASS (Gmail app password), NOTIFY_TO.
