/*
# NeighborAid demonstration data

1. Demo records
- Fictional community profiles for Maya, Jordan, Priya, and admin Alex.
- Nine useful item categories and nine realistic listings.
- Example approved, pending and completed borrow requests.
- Reviews and notifications demonstrating trust and activity.

2. Safety
- Demo records contain no real personal information.
- Records are intentionally readable through the public browsing policies for presentation.
- Authentication-created records continue to follow the owner policies from the foundation migration.
*/

INSERT INTO profiles (id, full_name, email, location, avatar_url, role, rating, review_count) VALUES
('10000000-0000-0000-0000-000000000001','Maya Chen','maya.demo@neighboraid.test','Riverside District','https://i.pravatar.cc/150?img=47','member',4.9,18),
('10000000-0000-0000-0000-000000000002','Jordan Ellis','jordan.demo@neighboraid.test','Oakview Heights','https://i.pravatar.cc/150?img=12','member',4.8,12),
('10000000-0000-0000-0000-000000000003','Priya Nair','priya.demo@neighboraid.test','Riverside District','https://i.pravatar.cc/150?img=32','member',5.0,9),
('10000000-0000-0000-0000-000000000004','Alex Morgan','admin.demo@neighboraid.test','NeighborAid HQ','https://i.pravatar.cc/150?img=68','admin',4.7,6)
ON CONFLICT (id) DO NOTHING;

INSERT INTO categories (id, name, icon) VALUES
('20000000-0000-0000-0000-000000000001','Tools','Wrench'),
('20000000-0000-0000-0000-000000000002','Electronics','Monitor'),
('20000000-0000-0000-0000-000000000003','Outdoor & Sports','TentTree'),
('20000000-0000-0000-0000-000000000004','Home & Kitchen','Home'),
('20000000-0000-0000-0000-000000000005','Books & Media','BookOpen'),
('20000000-0000-0000-0000-000000000006','Photography','Camera')
ON CONFLICT (id) DO NOTHING;

INSERT INTO items (id, owner_id, name, category_id, description, image_url, condition, location, availability, sharing_type, rental_price, availability_notes, is_featured) VALUES
('30000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','Cordless Electric Drill','20000000-0000-0000-0000-000000000001','A reliable 18V cordless drill with two batteries, charger, and a starter bit set. Perfect for weekend projects and small repairs.','https://images.pexels.com/photos/30413428/pexels-photo-30413428.jpeg?auto=compress&cs=tinysrgb&h=650&w=940','Excellent','Riverside District','Available','Borrow',NULL,'Available evenings and weekends.',true),
('30000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002','HD Presentation Projector','20000000-0000-0000-0000-000000000002','Bright 1080p projector with HDMI cable and carry case. Great for movie nights, club presentations, and study groups.','https://images.pexels.com/photos/6476776/pexels-photo-6476776.jpeg?auto=compress&cs=tinysrgb&h=650&w=940','Like new','Oakview Heights','Available','Both',8.00,'Pick up from the lobby after 5pm.',true),
('30000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000003','Four-Person Camping Tent','20000000-0000-0000-0000-000000000003','Weatherproof four-person tent with rain fly, footprint, and storage bag. Easy setup with color-coded poles.','https://images.pexels.com/photos/2526025/pexels-photo-2526025.jpeg?auto=compress&cs=tinysrgb&h=650&w=940','Good','Riverside District','Available','Borrow',NULL,'Please return clean and fully dry.',true),
('30000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000002','City Commuter Bicycle','20000000-0000-0000-0000-000000000003','Comfortable step-through city bicycle with front basket, lights, and a secure U-lock. Medium frame.','https://images.pexels.com/photos/32403277/pexels-photo-32403277.jpeg?auto=compress&cs=tinysrgb&h=650&w=940','Good','Oakview Heights','Available','Rent',5.00,'Helmet included on request.',false),
('30000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000001','DSLR Camera Kit','20000000-0000-0000-0000-000000000006','Entry-level DSLR with 18-55mm lens, memory card, spare battery, and a simple carrying bag.','https://images.pexels.com/photos/9095/pexels-photo.jpg?auto=compress&cs=tinysrgb&h=650&w=940','Excellent','Riverside District','Currently borrowed','Both',15.00,'Includes a quick-start guide.',true),
('30000000-0000-0000-0000-000000000006','10000000-0000-0000-0000-000000000003','Beginner Gardening Tools','20000000-0000-0000-0000-000000000004','Hand trowel, pruners, gloves, kneeling pad, and small watering can in a compact tote.','https://images.pexels.com/photos/1301856/pexels-photo-1301856.jpeg?auto=compress&cs=tinysrgb&h=650&w=940','Good','Riverside District','Available','Borrow',NULL,'Happy to share beginner planting tips.',false),
('30000000-0000-0000-0000-000000000007','10000000-0000-0000-0000-000000000001','The Community Cookbook Set','20000000-0000-0000-0000-000000000005','A hand-picked set of six cookbooks covering quick meals, baking, and vegetarian favorites.','https://images.pexels.com/photos/1591447/pexels-photo-1591447.jpeg?auto=compress&cs=tinysrgb&h=650&w=940','Excellent','Riverside District','Available','Borrow',NULL,'Keep for up to two weeks.',false),
('30000000-0000-0000-0000-000000000008','10000000-0000-0000-0000-000000000002','Compact Laptop Stand','20000000-0000-0000-0000-000000000002','Adjustable aluminum laptop stand that folds flat for transport. A comfortable upgrade for study sessions.','https://images.pexels.com/photos/205316/pexels-photo-205316.jpeg?auto=compress&cs=tinysrgb&h=650&w=940','Like new','Oakview Heights','Available','Borrow',NULL,'Sanitized between each share.',false),
('30000000-0000-0000-0000-000000000009','10000000-0000-0000-0000-000000000003','Baking Starter Set','20000000-0000-0000-0000-000000000004','Mixing bowls, digital scale, loaf pan, cooling rack, and reusable baking mats.','https://images.pexels.com/photos/1721932/pexels-photo-1721932.jpeg?auto=compress&cs=tinysrgb&h=650&w=940','Excellent','Riverside District','Available','Borrow',NULL,'Great for first-time bakers.',false)
ON CONFLICT (id) DO NOTHING;

INSERT INTO borrow_requests (id, item_id, borrower_id, owner_id, start_date, end_date, request_type, message, response_message, status) VALUES
('40000000-0000-0000-0000-000000000001','30000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001',CURRENT_DATE + 2,CURRENT_DATE + 5,'Borrow','I am putting up shelves in my new apartment. I will return it clean and charged.','Sounds good. I can leave it with the concierge.','Approved'),
('40000000-0000-0000-0000-000000000002','30000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000003',CURRENT_DATE + 7,CURRENT_DATE + 9,'Borrow','Planning a small weekend trip with two friends.','', 'Pending'),
('40000000-0000-0000-0000-000000000003','30000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001',CURRENT_DATE - 20,CURRENT_DATE - 16,'Borrow','I would love to use this for a family event.','Returned in great condition.','Completed')
ON CONFLICT (id) DO NOTHING;

INSERT INTO messages (request_id, sender_id, recipient_id, body) VALUES
('40000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001','Thanks Maya, I will pick it up Tuesday evening.'),
('40000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000003','Perfect. I will label the bag with your name.');

INSERT INTO notifications (user_id, kind, title, body, link) VALUES
('10000000-0000-0000-0000-000000000001','request','New borrow request','Priya requested your Cordless Electric Drill.','/requests'),
('10000000-0000-0000-0000-000000000003','approved','Request approved','Maya approved your request for the Cordless Electric Drill.','/borrowings'),
('10000000-0000-0000-0000-000000000001','review','New review','Priya left you a 5-star review.','/profile');

INSERT INTO reviews (request_id, reviewer_id, reviewee_id, rating, body) VALUES
('40000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001',5,'Maya was thoughtful and communicative. The camera kit was exactly as described.'),
('40000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000003',5,'Priya took great care of the kit and returned everything promptly.');

UPDATE categories c SET item_count = (SELECT count(*) FROM items i WHERE i.category_id = c.id);
