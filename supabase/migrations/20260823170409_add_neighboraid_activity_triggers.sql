/*
# NeighborAid: automatic activity notifications

1. Behavior
- New borrow requests notify the item owner.
- Approved or rejected requests notify the borrower.
- New messages notify the recipient.
- Completed reviews notify the reviewee.

2. Security
- Trigger functions run with a fixed search path and are not exposed as client-callable functions.
- Notifications are written server-side so users cannot impersonate another sender.
*/

CREATE OR REPLACE FUNCTION public.notify_borrow_request()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF TG_OP = 'INSERT' AND NEW.owner_id IS NOT NULL THEN
    INSERT INTO notifications (user_id, kind, title, body, link)
    VALUES (NEW.owner_id, 'request', 'New borrow request', 'A neighbor requested one of your items.', '/requests');
  ELSIF TG_OP = 'UPDATE' AND OLD.status IS DISTINCT FROM NEW.status AND NEW.borrower_id IS NOT NULL THEN
    IF NEW.status = 'Approved' THEN
      INSERT INTO notifications (user_id, kind, title, body, link)
      VALUES (NEW.borrower_id, 'approved', 'Request approved', 'Your borrow request was approved.', '/borrowings');
    ELSIF NEW.status = 'Rejected' THEN
      INSERT INTO notifications (user_id, kind, title, body, link)
      VALUES (NEW.borrower_id, 'rejected', 'Request declined', 'Your borrow request was declined.', '/borrowings');
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS borrow_request_activity_trigger ON borrow_requests;
CREATE TRIGGER borrow_request_activity_trigger
AFTER INSERT OR UPDATE OF status ON borrow_requests
FOR EACH ROW EXECUTE FUNCTION public.notify_borrow_request();

CREATE OR REPLACE FUNCTION public.notify_new_message()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO notifications (user_id, kind, title, body, link)
  VALUES (NEW.recipient_id, 'message', 'New message', 'You received a new message about a shared item.', '/messages');
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS message_activity_trigger ON messages;
CREATE TRIGGER message_activity_trigger
AFTER INSERT ON messages
FOR EACH ROW EXECUTE FUNCTION public.notify_new_message();

CREATE OR REPLACE FUNCTION public.notify_new_review()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO notifications (user_id, kind, title, body, link)
  VALUES (NEW.reviewee_id, 'review', 'New review', 'Someone left you a new community review.', '/profile');
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS review_activity_trigger ON reviews;
CREATE TRIGGER review_activity_trigger
AFTER INSERT ON reviews
FOR EACH ROW EXECUTE FUNCTION public.notify_new_review();
