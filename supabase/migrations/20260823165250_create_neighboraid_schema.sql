/*
# NeighborAid foundation schema

1. New Tables
- `profiles`: public user profiles, roles, contact and rating summary.
- `categories`: item categories.
- `items`: item listings with sharing rules, availability and owner.
- `borrow_requests`: borrower requests with owner decisions and status lifecycle.
- `messages`: direct request-linked conversations.
- `notifications`: in-app activity alerts.
- `reviews`: post-borrowing ratings and written feedback.
- `reports`: item and user complaints for admins.

2. Security
- Row Level Security is enabled on every table.
- Public browsing is available for categories, active item listings and public profiles.
- Authenticated users may manage only their own profiles, items and outgoing requests.
- Item owners may manage incoming requests for their listings.
- Messages, notifications and reviews are restricted to relevant users.
- Admin access is enforced through the profile role.

3. Notes
- Supabase Auth remains the source of truth for passwords and sessions.
- Profile rows are created after signup and demo profile rows are provided for presentation data.
- Item images use image_url for a practical prototype without requiring storage setup.
*/

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS profiles (
  id uuid PRIMARY KEY,
  full_name text NOT NULL,
  email text UNIQUE,
  phone text,
  location text NOT NULL DEFAULT 'Riverside District',
  avatar_url text,
  role text NOT NULL DEFAULT 'member' CHECK (role IN ('member','admin')),
  is_active boolean NOT NULL DEFAULT true,
  rating numeric(3,2) NOT NULL DEFAULT 0,
  review_count integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text UNIQUE NOT NULL,
  icon text NOT NULL DEFAULT 'Package',
  item_count integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid REFERENCES profiles(id) ON DELETE SET NULL,
  name text NOT NULL,
  category_id uuid REFERENCES categories(id) ON DELETE SET NULL,
  description text NOT NULL,
  image_url text NOT NULL,
  condition text NOT NULL DEFAULT 'Good' CHECK (condition IN ('Like new','Excellent','Good','Fair')),
  location text NOT NULL DEFAULT 'Riverside District',
  availability text NOT NULL DEFAULT 'Available' CHECK (availability IN ('Available','Currently borrowed','Unavailable')),
  sharing_type text NOT NULL DEFAULT 'Borrow' CHECK (sharing_type IN ('Borrow','Rent','Both')),
  rental_price numeric(10,2),
  availability_notes text,
  is_featured boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS borrow_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  item_id uuid NOT NULL REFERENCES items(id) ON DELETE CASCADE,
  borrower_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  owner_id uuid REFERENCES profiles(id) ON DELETE SET NULL,
  start_date date NOT NULL,
  end_date date NOT NULL,
  request_type text NOT NULL DEFAULT 'Borrow' CHECK (request_type IN ('Borrow','Rent')),
  message text,
  response_message text,
  status text NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending','Approved','Rejected','Cancelled','Active','Returned','Completed')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (end_date >= start_date)
);

CREATE TABLE IF NOT EXISTS messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id uuid REFERENCES borrow_requests(id) ON DELETE SET NULL,
  sender_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  recipient_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  body text NOT NULL,
  read_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  kind text NOT NULL,
  title text NOT NULL,
  body text NOT NULL,
  link text,
  is_read boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reviews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id uuid REFERENCES borrow_requests(id) ON DELETE SET NULL,
  reviewer_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  reviewee_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  rating integer NOT NULL CHECK (rating BETWEEN 1 AND 5),
  body text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (request_id, reviewer_id, reviewee_id)
);

CREATE TABLE IF NOT EXISTS reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  target_item_id uuid REFERENCES items(id) ON DELETE SET NULL,
  target_user_id uuid REFERENCES profiles(id) ON DELETE SET NULL,
  reason text NOT NULL,
  description text NOT NULL,
  status text NOT NULL DEFAULT 'Open' CHECK (status IN ('Open','Reviewing','Resolved','Dismissed')),
  resolution text,
  created_at timestamptz NOT NULL DEFAULT now(),
  resolved_at timestamptz
);

CREATE INDEX IF NOT EXISTS items_category_idx ON items(category_id);
CREATE INDEX IF NOT EXISTS items_owner_idx ON items(owner_id);
CREATE INDEX IF NOT EXISTS items_availability_idx ON items(availability);
CREATE INDEX IF NOT EXISTS requests_borrower_idx ON borrow_requests(borrower_id);
CREATE INDEX IF NOT EXISTS requests_owner_idx ON borrow_requests(owner_id);
CREATE INDEX IF NOT EXISTS notifications_user_idx ON notifications(user_id, is_read);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE items ENABLE ROW LEVEL SECURITY;
ALTER TABLE borrow_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "public read categories" ON categories;
CREATE POLICY "public read categories" ON categories FOR SELECT TO anon, authenticated USING (true);
DROP POLICY IF EXISTS "authenticated manage categories" ON categories;
CREATE POLICY "authenticated manage categories" ON categories FOR ALL TO authenticated USING (EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role = 'admin')) WITH CHECK (EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role = 'admin'));

DROP POLICY IF EXISTS "public read active items" ON items;
CREATE POLICY "public read active items" ON items FOR SELECT TO anon, authenticated USING (availability <> 'Unavailable');
DROP POLICY IF EXISTS "owners insert items" ON items;
CREATE POLICY "owners insert items" ON items FOR INSERT TO authenticated WITH CHECK (owner_id = auth.uid());
DROP POLICY IF EXISTS "owners update items" ON items;
CREATE POLICY "owners update items" ON items FOR UPDATE TO authenticated USING (owner_id = auth.uid()) WITH CHECK (owner_id = auth.uid());
DROP POLICY IF EXISTS "owners delete items" ON items;
CREATE POLICY "owners delete items" ON items FOR DELETE TO authenticated USING (owner_id = auth.uid());

DROP POLICY IF EXISTS "public read profiles" ON profiles;
CREATE POLICY "public read profiles" ON profiles FOR SELECT TO anon, authenticated USING (is_active = true OR id = auth.uid());
DROP POLICY IF EXISTS "users create profile" ON profiles;
CREATE POLICY "users create profile" ON profiles FOR INSERT TO authenticated WITH CHECK (id = auth.uid());
DROP POLICY IF EXISTS "users update profile" ON profiles;
CREATE POLICY "users update profile" ON profiles FOR UPDATE TO authenticated USING (id = auth.uid()) WITH CHECK (id = auth.uid());

DROP POLICY IF EXISTS "users read own requests" ON borrow_requests;
CREATE POLICY "users read own requests" ON borrow_requests FOR SELECT TO authenticated USING (borrower_id = auth.uid() OR owner_id = auth.uid());
DROP POLICY IF EXISTS "users create requests" ON borrow_requests;
CREATE POLICY "users create requests" ON borrow_requests FOR INSERT TO authenticated WITH CHECK (borrower_id = auth.uid());
DROP POLICY IF EXISTS "borrowers update requests" ON borrow_requests;
CREATE POLICY "borrowers update requests" ON borrow_requests FOR UPDATE TO authenticated USING (borrower_id = auth.uid() OR owner_id = auth.uid()) WITH CHECK (borrower_id = auth.uid() OR owner_id = auth.uid());
DROP POLICY IF EXISTS "owners delete requests" ON borrow_requests;
CREATE POLICY "owners delete requests" ON borrow_requests FOR DELETE TO authenticated USING (borrower_id = auth.uid() OR owner_id = auth.uid());

DROP POLICY IF EXISTS "participants read messages" ON messages;
CREATE POLICY "participants read messages" ON messages FOR SELECT TO authenticated USING (sender_id = auth.uid() OR recipient_id = auth.uid());
DROP POLICY IF EXISTS "participants send messages" ON messages;
CREATE POLICY "participants send messages" ON messages FOR INSERT TO authenticated WITH CHECK (sender_id = auth.uid());
DROP POLICY IF EXISTS "recipients update messages" ON messages;
CREATE POLICY "recipients update messages" ON messages FOR UPDATE TO authenticated USING (recipient_id = auth.uid()) WITH CHECK (recipient_id = auth.uid());

DROP POLICY IF EXISTS "users read notifications" ON notifications;
CREATE POLICY "users read notifications" ON notifications FOR SELECT TO authenticated USING (user_id = auth.uid());
DROP POLICY IF EXISTS "users update notifications" ON notifications;
CREATE POLICY "users update notifications" ON notifications FOR UPDATE TO authenticated USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

DROP POLICY IF EXISTS "public read reviews" ON reviews;
CREATE POLICY "public read reviews" ON reviews FOR SELECT TO anon, authenticated USING (true);
DROP POLICY IF EXISTS "users create reviews" ON reviews;
CREATE POLICY "users create reviews" ON reviews FOR INSERT TO authenticated WITH CHECK (reviewer_id = auth.uid());

DROP POLICY IF EXISTS "users read reports" ON reports;
CREATE POLICY "users read reports" ON reports FOR SELECT TO authenticated USING (reporter_id = auth.uid() OR EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role = 'admin'));
DROP POLICY IF EXISTS "users create reports" ON reports;
CREATE POLICY "users create reports" ON reports FOR INSERT TO authenticated WITH CHECK (reporter_id = auth.uid());
DROP POLICY IF EXISTS "admins update reports" ON reports;
CREATE POLICY "admins update reports" ON reports FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role = 'admin')) WITH CHECK (EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role = 'admin'));
