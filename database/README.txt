DEMONIO CLOUD SETUP

1. Your existing Supabase project must contain public.players, public.levels
   (IDs 1 through 12), and public.player_progress from the original SQL.
2. In the Supabase SQL Editor, open a NEW query and paste the entire contents
   of database/supabase_setup.sql. Click Run. This migration adds four RPCs
   and an idempotency-receipt table without removing existing data. It revokes
   direct client writes to player tables; all game writes go via the RPCs.
3. Under Authentication / Sign In or Providers, check that Email sign-in
   and new user registration are enabled. Keep email confirmation enabled.
   The default email service may restrict which recipients can receive mail;
   configure custom SMTP if necessary. If the confirmation link's destination
   does not open the game, return to the game and log in after confirmation.
4. Open project.godot in Godot 4 and run F5. Register with player name, email,
   and a password of at least 8 characters. Confirm email when requested and
   use Log In. Existing accounts use their email/password. Credentials are
   not saved to disk. The public project URL and publishable key are already
   configured in scripts/network/supabase_client.gd.
5. Complete Level 1. Check public.players and public.player_progress in
   Table Editor. Player should unlock Level 2; leaderboard shows global
   top 100 signed-in player totals. Close and reopen game, log in with the
   same account and confirm progress. Use another account to test isolation.
6. Play Offline keeps the prior local profile and developer testing mode.
   Online mode follows normal sequential unlocks; offline test scores never
   upload. Old local scores are not imported into an online profile.
7. Network interruption after login queues completed online runs locally
   and retries every 15 seconds; the queue persists per account and retries
   on next login. The server deduplicates receipts. If sync is stuck, check
   SQL migration, connectivity and login. Database errors can block later
   queued runs until corrected. Do not delete the queue unless discarding
   unsent progress intentionally.

Security: email/password are handled by Supabase Auth; no database password
or secret/service-role key is included. RLS protects private progress;
server RPC checks identity and sequential unlocks, derives bounded scores,
and exposes only display names and aggregate scores to authenticated players.
Game duration and death counts originate from the client, so this is not
cheat-proof. A competitive production release needs trusted run validation.
The public leaderboard may show any registered player's chosen display name.
No automatic migration of local scores, password reset UI, or persistent
login is included. The project is not live-tested in this editing environment.
