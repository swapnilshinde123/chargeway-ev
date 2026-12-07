# Chargeway — standalone EV booking platform

Mobile-first redesign and Vercel migration of the existing Chargeway application. Offline station payment only. No wallet, payment gateway, or payment-success simulation.

## Run

Node 24+, `npm ci`, `npm run dev`. Build: `npm run build`. Tests: `npm test`.

## Deployment status

Prepared for Vercel. This source is not yet published to Vercel. Google OAuth and live database credentials are not configured. Demo mode works independently and is clearly labelled. Do not represent demo reservations as real.

## Vercel deployment

Import this repository as a Vercel project, using `npm run build` and `dist/client`. The included `vercel.json` routes API requests to `api/handler.js`. Public frontend files never contain secrets.

Set environment variables in Vercel's secure project settings:

- `APP_URL`: final HTTPS origin, such as `https://your-project.vercel.app`.
- `AUTH_GOOGLE_ID`: Google OAuth web client ID.
- `AUTH_GOOGLE_SECRET`: Google OAuth web client secret.
- `AUTH_SECRET`: a random session encryption secret (generate with `openssl rand -base64 32`).
- `TURSO_DATABASE_URL`, `TURSO_AUTH_TOKEN`: a dedicated remote libSQL/Turso database.
- `ADMIN_EMAILS`: exact, comma-separated verified administrator emails. Never grant the first signup admin rights.

Create a fresh libSQL database and apply the preserved initial booking migration with `npm run db:migrate` from a secure environment where the database variables are set. The command refuses to replay the initial migration over an existing users table. It inserts no production demo data. Existing records in the old hosting database are not automatically transferred; any needed migration must include an explicitly reviewed export/import and identity mapping.

### Google Cloud setup

1. Create/select a Google Cloud project and configure Google Auth Platform branding and audience.
2. Set app name to Chargeway and supply the real support email and authorized domain. For external testing, add your test Google accounts; publish the OAuth app when ready for general use.
3. Create an OAuth client of type Web application.
4. Add the exact Vercel origin as an authorized JavaScript origin.
5. Add `https://YOUR_VERCEL_DOMAIN/api/auth/callback/google` as the exact authorized redirect URI.
6. Put client ID and secret in Vercel environment settings, then redeploy. Never paste secrets into source or chat.
7. Test Google sign-in, callback return to selected booking, server-side slot revalidation, logout and permission isolation on the deployed domain.

The implementation uses Auth.js Google OpenID Connect with verified email, encrypted session cookies, state/PKCE protections and same-origin redirects. It reads identity from the validated server session. It does not trust client-supplied identity headers and has no ChatGPT sign-in dependency.

Official setup references: https://authjs.dev/getting-started/providers/google and https://vercel.com/docs/functions/runtimes/node-js.

## Customer experience

Responsive light/green landing page, real Leaflet map, synchronized selected station card, map/list mobile switch, city/search/connector/power/status filters, sorting, saved stations, bottom navigation, vehicle picker, charger compatibility selection, compact month calendar, small time-slot boxes, review summary, confirmation modal, booking tabs and cancellation.

Demo mode includes illustrative Maharashtra stations, fictional network names and explicitly labelled prices/waits. Demo bookings and vehicles are stored only on the current device. They cannot reserve production chargers. The external Open Charge Map discovery explorer is preserved at `/directory`; it requires the original user-supplied key. External stations remain unbookable.

## Backend retained

Approved owner onboarding, station review/publication, charger prices/status, maintenance blocks, holds, pending/instant bookings, owner approval/rejection, manual ID check-in, meter-based session start/completion, cancellation, in-app notifications and audits. Database constraints prevent overlap and preserve the booked price/policy.

## Verification

- 44 API workflow checks passed using the SQLite schema.
- 12 concurrent writers: one reserved slot and 11 overlap rejections.
- libSQL migration/transaction adapter, spoofed identity rejection and unconfigured OAuth behaviour passed.
- Browser demo journey reached confirmation through vehicle, charger, calendar and slot selection.
- Mobile-width landing and slot layouts checked at 375 CSS pixels; no horizontal text overflow in the inspected headings, paragraphs, links and buttons.

Live Google OAuth, remote Turso and Vercel deployment are not end-to-end verified until connected and configured. The full original marketplace specification is not complete: live telemetry, real queues, QR scanning, secure verification documents, staff permissions, advanced rescheduling, email/push/SMS and real curated vehicle specifications still need implementation. One simultaneous session per physical charger is supported. No online payments are planned.
