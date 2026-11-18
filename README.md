# Queenswood Cottage — Hotel Booking Website

React + Vite + Tailwind CSS frontend, Express/Node API, Supabase PostgreSQL + Storage. This uses Supabase instead of MongoDB as requested.

## Setup
1. Create a Supabase project. Run `supabase/schema.sql` in SQL Editor.
2. In Supabase Storage, create a **public** bucket named `hotel-media` (schema attempts to create it).
3. Copy `server/.env.example` to `server/.env`, and `client/.env.example` to `client/.env`.
4. Set `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `JWT_SECRET` in server env. **Never put service role key in client env.**
5. In separate terminals: `cd server && npm install && npm run dev`; `cd client && npm install && npm run dev`.
6. Open http://localhost:5173. Admin: http://localhost:5173/admin.

## Features
- Responsive Sri Lankan heritage landing page, rooms, experiences, gallery, video hero, animation transitions
- Booking requests stored in Supabase; admin can update booking status
- JWT-protected admin login, room CRUD, gallery/media CRUD, upload to Supabase Storage, hero settings
- Sample Unsplash remote photography placeholders (replace with licensed hotel photos in admin)
- No payment integration; bookings are requests, not confirmed reservations or live inventory

## Security / deployment
Use HTTPS, set restrictive `CLIENT_ORIGIN`, strong admin password and JWT secret, and rotate credentials before production. The Express server owns all service-role database operations; never expose this key in the browser. Public media URLs are intentionally visible. Add rate limiting, audit logs, and transactional availability checking before accepting real paid reservations.


## Premium multi-page redesign
Public routes: `/`, `/about`, `/rooms`, `/rooms/:id`, `/dining`, `/experiences`, `/gallery`, `/contact`. Admin remains `/admin`.
Frontend files are now organized into `src/pages`, `src/components`, and `src/lib`.

**Note:** This inherited backend uses Supabase PostgreSQL and Supabase Storage, **not MongoDB**. Bookings are requests, not guaranteed availability reservations. Configure the server `.env` and database schema before enabling live bookings.


## Google Reviews & Google Maps (admin-managed)

1. Run the updated `supabase/schema.sql` in Supabase SQL Editor to create `public.reviews`.
2. Restart the Express server. Log in at `/admin`.
3. In **Settings**, enter `google_maps_embed_url` from Google Maps > Share > Embed a map > Copy HTML. Paste **only the HTTPS URL inside `src="..."`**, not the full iframe HTML. The URL must start `https://www.google.com/maps/embed?...`.
4. Optionally enter `contact_address`, `google_reviews_url` (your genuine Google Business Profile reviews link), `google_rating` and `google_review_count`. Verify the rating/count before entering them; they are manual values, not synced live.
5. In **Reviews**, add authentic review author, star rating (1-5), comment, optional Google review link and publication date. Edit/delete entries from the list. Only use genuine reviews with appropriate permission/attribution.

**Note:** Reviews and aggregate rating are admin-managed, not live Google API data. Automatic Google review synchronization requires a separately configured, authorized Google Business Profile integration and is not included. No map appears until a real hotel map URL is configured.
