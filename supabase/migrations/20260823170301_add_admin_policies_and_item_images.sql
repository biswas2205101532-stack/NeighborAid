/*
# NeighborAid: admin policies, notifications insert, item_images table

1. New Tables
- `item_images`: multiple images per item listing (gallery support).

2. Policy Updates
- profiles: admin can UPDATE any profile (activate/deactivate users, change roles).
- items: admin can DELETE any item (remove inappropriate listings).
- borrow_requests: admin can SELECT all requests (oversight).
- notifications: authenticated users can INSERT their own notifications (for demo/testing).
- reviews: authenticated users can DELETE their own reviews.

3. Security
- Admin access is enforced through profile role checks.
- Users still cannot modify other users' data.
- All new tables have RLS enabled.
*/

CREATE TABLE IF NOT EXISTS item_images (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  item_id uuid NOT NULL REFERENCES items(id) ON DELETE CASCADE,
  image_url text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS item_images_item_idx ON item_images(item_id);

ALTER TABLE item_images ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "public read item images" ON item_images;
CREATE POLICY "public read item images" ON item_images FOR SELECT
TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "owners insert item images" ON item_images;
CREATE POLICY "owners insert item images" ON item_images FOR INSERT
TO authenticated WITH CHECK (
  EXISTS (SELECT 1 FROM items WHERE items.id = item_id AND items.owner_id = auth.uid())
);

DROP POLICY IF EXISTS "owners delete item images" ON item_images;
CREATE POLICY "owners delete item images" ON item_images FOR DELETE
TO authenticated USING (
  EXISTS (SELECT 1 FROM items WHERE items.id = item_id AND items.owner_id = auth.uid())
);

-- Admin can update any profile (activate/deactivate, role management)
DROP POLICY IF EXISTS "admin update profiles" ON profiles;
CREATE POLICY "admin update profiles" ON profiles FOR UPDATE
TO authenticated
USING (EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin'))
WITH CHECK (EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin'));

-- Admin can delete any item (remove inappropriate listings)
DROP POLICY IF EXISTS "admin delete items" ON items;
CREATE POLICY "admin delete items" ON items FOR DELETE
TO authenticated USING (
  owner_id = auth.uid() OR EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
);

-- Admin can read all borrow requests
DROP POLICY IF EXISTS "admin read all requests" ON borrow_requests;
CREATE POLICY "admin read all requests" ON borrow_requests FOR SELECT
TO authenticated USING (
  borrower_id = auth.uid() OR owner_id = auth.uid() OR
  EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
);

-- Allow authenticated users to insert their own notifications (for system/demo)
DROP POLICY IF EXISTS "users insert notifications" ON notifications;
CREATE POLICY "users insert notifications" ON notifications FOR INSERT
TO authenticated WITH CHECK (user_id = auth.uid());

-- Allow users to delete their own reviews
DROP POLICY IF EXISTS "users delete reviews" ON reviews;
CREATE POLICY "users delete reviews" ON reviews FOR DELETE
TO authenticated USING (reviewer_id = auth.uid());

-- Allow admin to read all messages (oversight)
DROP POLICY IF EXISTS "admin read all messages" ON messages;
CREATE POLICY "admin read all messages" ON messages FOR SELECT
TO authenticated USING (
  sender_id = auth.uid() OR recipient_id = auth.uid() OR
  EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
);
