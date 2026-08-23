/*
# NeighborAid: borrowing records, conversations, and admin visibility

1. New Tables
- `borrowings`: tracks approved requests through active, returned, and completed states.
- `conversations`: groups related messages between two users and an optional borrow request.

2. Security
- Participants can read their own conversations and messages.
- Participants can create conversations and borrowings for requests they own or received.
- Admins can read all borrowing and conversation records.
- Admins can view inactive profiles while regular users only see active profiles.
*/

CREATE TABLE IF NOT EXISTS borrowings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id uuid NOT NULL UNIQUE REFERENCES borrow_requests(id) ON DELETE CASCADE,
  item_id uuid NOT NULL REFERENCES items(id) ON DELETE CASCADE,
  borrower_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  owner_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  start_date date NOT NULL,
  end_date date NOT NULL,
  status text NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Returned','Completed')),
  returned_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id uuid REFERENCES borrow_requests(id) ON DELETE SET NULL,
  participant_one uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  participant_two uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  last_message_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (participant_one <> participant_two)
);

CREATE INDEX IF NOT EXISTS borrowings_borrower_idx ON borrowings(borrower_id);
CREATE INDEX IF NOT EXISTS borrowings_owner_idx ON borrowings(owner_id);
CREATE INDEX IF NOT EXISTS conversations_participants_idx ON conversations(participant_one, participant_two);

ALTER TABLE borrowings ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "participants read borrowings" ON borrowings;
CREATE POLICY "participants read borrowings" ON borrowings FOR SELECT TO authenticated USING (
  borrower_id = auth.uid() OR owner_id = auth.uid() OR
  EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
);
DROP POLICY IF EXISTS "participants insert borrowings" ON borrowings;
CREATE POLICY "participants insert borrowings" ON borrowings FOR INSERT TO authenticated WITH CHECK (
  borrower_id = auth.uid() OR owner_id = auth.uid()
);
DROP POLICY IF EXISTS "participants update borrowings" ON borrowings;
CREATE POLICY "participants update borrowings" ON borrowings FOR UPDATE TO authenticated USING (
  borrower_id = auth.uid() OR owner_id = auth.uid() OR
  EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
) WITH CHECK (
  borrower_id = auth.uid() OR owner_id = auth.uid() OR
  EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
);

DROP POLICY IF EXISTS "participants read conversations" ON conversations;
CREATE POLICY "participants read conversations" ON conversations FOR SELECT TO authenticated USING (
  participant_one = auth.uid() OR participant_two = auth.uid() OR
  EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
);
DROP POLICY IF EXISTS "participants create conversations" ON conversations;
CREATE POLICY "participants create conversations" ON conversations FOR INSERT TO authenticated WITH CHECK (
  participant_one = auth.uid() OR participant_two = auth.uid()
);
DROP POLICY IF EXISTS "participants update conversations" ON conversations;
CREATE POLICY "participants update conversations" ON conversations FOR UPDATE TO authenticated USING (
  participant_one = auth.uid() OR participant_two = auth.uid()
) WITH CHECK (
  participant_one = auth.uid() OR participant_two = auth.uid()
);

DROP POLICY IF EXISTS "admin read inactive profiles" ON profiles;
CREATE POLICY "admin read inactive profiles" ON profiles FOR SELECT TO authenticated USING (
  is_active = true OR id = auth.uid() OR
  EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
);

DROP POLICY IF EXISTS "admin read all items" ON items;
CREATE POLICY "admin read all items" ON items FOR SELECT TO authenticated USING (
  availability <> 'Unavailable' OR owner_id = auth.uid() OR
  EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
);
