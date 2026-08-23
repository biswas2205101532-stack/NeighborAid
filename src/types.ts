export type Profile = {
  id: string;
  full_name: string;
  email: string | null;
  phone: string | null;
  location: string;
  avatar_url: string | null;
  role: 'member' | 'admin';
  is_active: boolean;
  rating: number;
  review_count: number;
};

export type Category = { id: string; name: string; icon: string; item_count: number };

export type Item = {
  id: string;
  owner_id: string | null;
  name: string;
  category_id: string | null;
  description: string;
  image_url: string;
  condition: string;
  location: string;
  availability: string;
  sharing_type: string;
  rental_price: number | null;
  availability_notes: string | null;
  is_featured: boolean;
  created_at: string;
  owner?: Profile | null;
  category?: Category | null;
};

export type BorrowRequest = {
  id: string;
  item_id: string;
  borrower_id: string;
  owner_id: string | null;
  start_date: string;
  end_date: string;
  request_type: string;
  message: string | null;
  response_message: string | null;
  status: string;
  created_at: string;
  item?: Item | null;
  borrower?: Profile | null;
  owner?: Profile | null;
};

export type Notification = { id: string; kind: string; title: string; body: string; link: string | null; is_read: boolean; created_at: string };
export type Message = { id: string; request_id: string | null; sender_id: string; recipient_id: string; body: string; created_at: string; sender?: Profile | null; recipient?: Profile | null };
export type Review = { id: string; request_id: string | null; reviewer_id: string; reviewee_id: string; rating: number; body: string; created_at: string; reviewer?: Profile | null; reviewee?: Profile | null };
export type Borrowing = { id: string; request_id: string; item_id: string; borrower_id: string; owner_id: string; start_date: string; end_date: string; status: 'Active' | 'Returned' | 'Completed'; returned_at: string | null; completed_at: string | null; item?: Item | null; owner?: Profile | null; borrower?: Profile | null };
export type Conversation = { id: string; request_id: string | null; participant_one: string; participant_two: string; last_message_at: string; participant?: Profile | null; request?: BorrowRequest | null };
export type Report = { id: string; reporter_id: string; target_item_id: string | null; target_user_id: string | null; reason: string; description: string; status: 'Open' | 'Reviewing' | 'Resolved' | 'Dismissed'; resolution: string | null; created_at: string; reporter?: Profile | null; item?: Item | null };
