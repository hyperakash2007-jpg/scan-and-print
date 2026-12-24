# Scan And Print — Bengali Multi-Shop Starter

This is the first development starter, not a production-ready SaaS yet.

## Included
- Bengali responsive frontend prototype (`public/index.html`)
- Demo shop creation stored only in the current browser (`localStorage`)
- Front + Back image upload and print layout preview
- Supabase PostgreSQL schema with shop membership and row-level security starter policies

## Run locally
Open `public/index.html` in a browser, or serve this folder with any static web server.

## Free-tier deployment plan
1. Create a Supabase project and run `supabase/schema.sql` in SQL Editor.
2. Configure Supabase Auth (email/password; add phone OTP only after configuring a provider).
3. Create a private Storage bucket for customer documents. Add strict policies so each shop can only access its own files.
4. Deploy the frontend to Vercel.
5. Add Supabase project URL and anon key as environment variables when the real Next.js/Supabase app is wired up.

## Not implemented yet
- Real authentication and multi-tenant shop onboarding
- Server-side atomic shop creation / invitation and staff roles
- Real customer QR upload endpoints and private file storage
- Automatic document edge detection, perspective correction and crop
- PDF generation with A4/Legal page templates
- Payment gateway / UPI verification
- Windows print companion app and one-click/automatic printing
- Super-admin authorization, subscriptions, audit logs, backups and retention controls

## Privacy and security
Do not upload real Aadhaar, PAN, voter ID, or other sensitive identity documents to this demo.
Production must use private storage, strict access controls, short retention, HTTPS, audit logging,
and explicit deletion workflows. Never put Supabase service-role keys in client-side code.
