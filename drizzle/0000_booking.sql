CREATE TABLE users(id TEXT PRIMARY KEY,email TEXT NOT NULL,name TEXT NOT NULL,created_at INTEGER NOT NULL);
CREATE TABLE owners(user_id TEXT PRIMARY KEY REFERENCES users(id),business TEXT NOT NULL,phone TEXT NOT NULL,address TEXT NOT NULL,state TEXT NOT NULL,city TEXT NOT NULL,website TEXT,notes TEXT,status TEXT NOT NULL DEFAULT 'submitted',review_notes TEXT,created_at INTEGER NOT NULL);
CREATE TABLE stations(id TEXT PRIMARY KEY,owner_id TEXT NOT NULL REFERENCES owners(user_id),name TEXT NOT NULL,address TEXT NOT NULL,city TEXT NOT NULL,state TEXT NOT NULL,lat REAL NOT NULL,lng REAL NOT NULL,phone TEXT NOT NULL,description TEXT,amenities TEXT NOT NULL DEFAULT '[]',status TEXT NOT NULL DEFAULT 'pending',open_min INTEGER NOT NULL DEFAULT 0,close_min INTEGER NOT NULL DEFAULT 1440,slot_min INTEGER NOT NULL DEFAULT 30,buffer_min INTEGER NOT NULL DEFAULT 0,advance_days INTEGER NOT NULL DEFAULT 30,approval_min INTEGER NOT NULL DEFAULT 60,instant INTEGER NOT NULL DEFAULT 0,policy TEXT NOT NULL,created_at INTEGER NOT NULL);
CREATE TABLE chargers(id TEXT PRIMARY KEY,station_id TEXT NOT NULL REFERENCES stations(id),name TEXT NOT NULL,connector TEXT NOT NULL,power REAL NOT NULL CHECK(power>0),price REAL NOT NULL CHECK(price>=0),status TEXT NOT NULL DEFAULT 'operational',capacity INTEGER NOT NULL DEFAULT 1 CHECK(capacity=1));
CREATE TABLE bookings(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),charger_id TEXT NOT NULL REFERENCES chargers(id),start_at INTEGER NOT NULL,end_at INTEGER NOT NULL,blocked_until INTEGER NOT NULL,status TEXT NOT NULL,expires_at INTEGER NOT NULL,price REAL NOT NULL,power REAL NOT NULL,policy TEXT NOT NULL,vehicle TEXT NOT NULL,reason TEXT,token TEXT UNIQUE,created_at INTEGER NOT NULL,CHECK(end_at>start_at),CHECK(blocked_until>=end_at));
CREATE TABLE booking_events(id TEXT PRIMARY KEY,booking_id TEXT NOT NULL REFERENCES bookings(id),actor_id TEXT NOT NULL,status TEXT NOT NULL,note TEXT,created_at INTEGER NOT NULL);
CREATE TABLE sessions(id TEXT PRIMARY KEY,booking_id TEXT UNIQUE NOT NULL REFERENCES bookings(id),start_at INTEGER NOT NULL,end_at INTEGER,start_meter REAL NOT NULL,end_meter REAL,source TEXT NOT NULL DEFAULT 'owner_manual');
CREATE TABLE notifications(id TEXT PRIMARY KEY,user_id TEXT NOT NULL,title TEXT NOT NULL,body TEXT NOT NULL,read_at INTEGER,created_at INTEGER NOT NULL);
CREATE TABLE audit(id TEXT PRIMARY KEY,actor_id TEXT NOT NULL,action TEXT NOT NULL,target_id TEXT NOT NULL,detail TEXT,created_at INTEGER NOT NULL);
CREATE TABLE vehicles(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),brand TEXT NOT NULL,model TEXT NOT NULL,connector TEXT NOT NULL,battery REAL NOT NULL CHECK(battery>0));
CREATE TABLE blocks(id TEXT PRIMARY KEY,charger_id TEXT NOT NULL REFERENCES chargers(id),start_at INTEGER NOT NULL,end_at INTEGER NOT NULL,reason TEXT NOT NULL,CHECK(end_at>start_at));
CREATE TABLE favourites(user_id TEXT NOT NULL REFERENCES users(id),station_id TEXT NOT NULL REFERENCES stations(id),PRIMARY KEY(user_id,station_id));
CREATE INDEX booking_charger_time ON bookings(charger_id,start_at,blocked_until);
CREATE INDEX booking_customer ON bookings(user_id,created_at);
CREATE INDEX station_owner ON stations(owner_id);
CREATE INDEX notification_user ON notifications(user_id,created_at);
CREATE TRIGGER prevent_booking_overlap BEFORE INSERT ON bookings WHEN NEW.status IN ('held','pending','confirmed','checked_in','charging') BEGIN
 SELECT RAISE(ABORT,'slot_unavailable') WHERE EXISTS(SELECT 1 FROM bookings b WHERE b.charger_id=NEW.charger_id AND b.start_at<NEW.blocked_until AND b.blocked_until>NEW.start_at AND (b.status IN ('confirmed','checked_in','charging') OR (b.status IN ('held','pending') AND b.expires_at>unixepoch()))) OR EXISTS(SELECT 1 FROM blocks WHERE charger_id=NEW.charger_id AND start_at<NEW.blocked_until AND end_at>NEW.start_at);
END;
CREATE TRIGGER prevent_booking_update_overlap BEFORE UPDATE OF status,start_at,end_at,blocked_until ON bookings WHEN NEW.status IN ('held','pending','confirmed','checked_in','charging') BEGIN
 SELECT RAISE(ABORT,'slot_unavailable') WHERE EXISTS(SELECT 1 FROM bookings b WHERE b.id!=NEW.id AND b.charger_id=NEW.charger_id AND b.start_at<NEW.blocked_until AND b.blocked_until>NEW.start_at AND (b.status IN ('confirmed','checked_in','charging') OR (b.status IN ('held','pending') AND b.expires_at>unixepoch()))) OR EXISTS(SELECT 1 FROM blocks WHERE charger_id=NEW.charger_id AND start_at<NEW.blocked_until AND end_at>NEW.start_at);
END;
CREATE TRIGGER prevent_block_overlap BEFORE INSERT ON blocks BEGIN
 SELECT RAISE(ABORT,'existing_reservation') WHERE EXISTS(SELECT 1 FROM bookings WHERE charger_id=NEW.charger_id AND start_at<NEW.end_at AND blocked_until>NEW.start_at AND (status IN ('confirmed','checked_in','charging') OR (status IN ('held','pending') AND expires_at>unixepoch())));
END;

CREATE TABLE transition_guards(ok INTEGER NOT NULL CHECK(ok=1));
CREATE TRIGGER clear_transition_guard AFTER INSERT ON transition_guards BEGIN DELETE FROM transition_guards; END;
