-- OCCC Database Seed Script
-- PostgreSQL compatible
-- Run after schema migration to populate test/demo data

-- ==================================================
-- USERS (Demo accounts for testing)
-- ==================================================

INSERT INTO users (id, email, name, apple_user_id, google_user_id, created_at, updated_at)
VALUES
  ('11111111-1111-1111-1111-111111111111', 'demo@occc.net', 'Demo User', '000123.abcdef1234567890abcdef1234567890.1234', NULL, NOW(), NOW()),
  ('22222222-2222-2222-2222-222222222222', 'test.ios@occc.net', 'iOS Test User', '000456.fedcba0987654321fedcba0987654321.5678', NULL, NOW(), NOW()),
  ('33333333-3333-3333-3333-333333333333', 'test.android@occc.net', 'Android Test User', NULL, '1234567890123456789012', NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- ==================================================
-- DEVICE REGISTRATIONS (Sample devices)
-- ==================================================

INSERT INTO device_registrations (id, user_id, push_token, platform, os_version, app_version, device_model, locale, timezone, created_at, updated_at)
VALUES
  ('aaaa1111-aaaa-1111-aaaa-111111111111', '11111111-1111-1111-1111-111111111111', 'demo_token_ios_001', 'ios', '17.2', '1.0.0', 'iPhone 15 Pro', 'en_US', 'America/New_York', NOW(), NOW()),
  ('bbbb2222-bbbb-2222-bbbb-222222222222', '11111111-1111-1111-1111-111111111111', 'demo_token_android_001', 'android', '14', '1.0.0', 'Pixel 8 Pro', 'en_US', 'America/New_York', NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- ==================================================
-- NOTIFICATION PREFERENCES
-- ==================================================

INSERT INTO notification_preferences (device_id, event_reminders, parking_alerts, announcements, emergency_alerts, marketing_updates)
VALUES
  ('aaaa1111-aaaa-1111-aaaa-111111111111', true, true, true, true, false),
  ('bbbb2222-bbbb-2222-bbbb-222222222222', true, true, true, true, false)
ON CONFLICT (device_id) DO UPDATE SET
  event_reminders = EXCLUDED.event_reminders,
  parking_alerts = EXCLUDED.parking_alerts,
  announcements = EXCLUDED.announcements,
  emergency_alerts = EXCLUDED.emergency_alerts,
  marketing_updates = EXCLUDED.marketing_updates;

-- ==================================================
-- EVENTS (Sample OCCC events)
-- ==================================================

CREATE TABLE IF NOT EXISTS events (
  id VARCHAR(255) PRIMARY KEY,
  title VARCHAR(500) NOT NULL,
  description TEXT,
  start_date TIMESTAMP WITH TIME ZONE NOT NULL,
  end_date TIMESTAMP WITH TIME ZONE NOT NULL,
  building VARCHAR(50),
  room_code VARCHAR(50),
  display_name VARCHAR(255),
  image_url TEXT,
  website_url TEXT,
  categories TEXT[], -- PostgreSQL array
  is_featured BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

INSERT INTO events (id, title, description, start_date, end_date, building, room_code, display_name, image_url, website_url, categories, is_featured)
VALUES
  ('evt_megacon_2025', 'Orlando MegaCon 2025', 'The Ultimate Fan Experience returns to Orlando! Join us for four days of comics, gaming, anime, and celebrity guests. Meet your favorite stars, shop from hundreds of vendors, and experience the best in pop culture entertainment.', '2025-02-15 09:00:00+00', '2025-02-18 18:00:00+00', 'West', NULL, 'West Building - Halls A-D', 'https://occc.net/images/events/megacon-2025.jpg', 'https://megaconventions.com', ARRAY['Convention', 'Entertainment'], true),

  ('evt_medical_conf', 'Florida Medical Conference 2025', 'Annual gathering of healthcare professionals from across Florida. Features keynote speakers, workshops, and networking opportunities.', '2025-02-20 08:00:00+00', '2025-02-22 17:00:00+00', 'North', 'N120', 'North Building - Hall N', 'https://occc.net/images/events/medical-conf.jpg', 'https://flmedicalconf.org', ARRAY['Conference', 'Medical'], false),

  ('evt_home_show', 'Orlando Home & Garden Show', 'Explore the latest in home improvement, landscaping, and interior design. Meet local contractors and get inspired for your next project.', '2025-03-01 10:00:00+00', '2025-03-03 18:00:00+00', 'South', NULL, 'South Building - Exhibit Halls', 'https://occc.net/images/events/home-show.jpg', 'https://orlandohomeshow.com', ARRAY['Trade Show', 'Consumer'], true),

  ('evt_tech_summit', 'Central Florida Tech Summit', 'Connect with tech leaders, startups, and innovators. Discover the latest trends in AI, cloud computing, and cybersecurity.', '2025-03-15 09:00:00+00', '2025-03-16 17:00:00+00', 'North', 'N220', 'North Building - Meeting Rooms', 'https://occc.net/images/events/tech-summit.jpg', 'https://cftechsummit.com', ARRAY['Conference', 'Technology'], false),

  ('evt_boat_show', 'Orlando International Boat Show', 'The largest boat show in Central Florida featuring yachts, fishing boats, and marine accessories.', '2025-04-05 10:00:00+00', '2025-04-07 18:00:00+00', 'West', NULL, 'West Building - Halls A-F', 'https://occc.net/images/events/boat-show.jpg', 'https://orlandoboatshow.com', ARRAY['Trade Show', 'Consumer', 'Marine'], true)
ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  description = EXCLUDED.description,
  start_date = EXCLUDED.start_date,
  end_date = EXCLUDED.end_date,
  updated_at = NOW();

-- ==================================================
-- ALERTS (Sample active alerts)
-- ==================================================

CREATE TABLE IF NOT EXISTS alerts (
  id VARCHAR(255) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  type VARCHAR(50) NOT NULL CHECK (type IN ('EMERGENCY', 'WARNING', 'INFO', 'MAINTENANCE')),
  priority VARCHAR(20) NOT NULL CHECK (priority IN ('HIGH', 'MEDIUM', 'LOW')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  expires_at TIMESTAMP WITH TIME ZONE,
  action_url TEXT,
  action_label VARCHAR(100),
  is_active BOOLEAN DEFAULT true
);

-- Clear old alerts and insert fresh ones
DELETE FROM alerts WHERE expires_at < NOW() OR is_active = false;

INSERT INTO alerts (id, title, message, type, priority, created_at, expires_at, action_url, action_label, is_active)
VALUES
  ('alert_weather_001', 'Weather Advisory', 'Thunderstorms expected this afternoon between 2-6 PM. Please move to interior areas if lightning is observed.', 'WARNING', 'HIGH', NOW(), NOW() + INTERVAL '10 hours', 'https://occc.net/weather', 'View Forecast', true),

  ('alert_parking_001', 'Parking Update', 'West Parking Garage is currently at 90% capacity. Please use South Parking for faster entry.', 'INFO', 'MEDIUM', NOW(), NULL, NULL, NULL, true),

  ('alert_maintenance_001', 'Restroom Maintenance', 'Restrooms on North Building Level 2 are temporarily closed for maintenance. Please use Level 1 or Level 3.', 'MAINTENANCE', 'LOW', NOW(), NOW() + INTERVAL '5 hours', NULL, NULL, true)
ON CONFLICT (id) DO UPDATE SET
  message = EXCLUDED.message,
  expires_at = EXCLUDED.expires_at,
  is_active = EXCLUDED.is_active;

-- ==================================================
-- POIS (Points of Interest)
-- ==================================================

CREATE TABLE IF NOT EXISTS pois (
  id VARCHAR(255) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  room_code VARCHAR(50),
  description TEXT,
  type VARCHAR(50) NOT NULL,
  building VARCHAR(50) NOT NULL,
  floor VARCHAR(20),
  coordinate_x DECIMAL(10, 2),
  coordinate_y DECIMAL(10, 2),
  amenities TEXT[],
  is_accessible BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

INSERT INTO pois (id, name, room_code, description, type, building, floor, coordinate_x, coordinate_y, amenities, is_accessible)
VALUES
  ('poi_restroom_w1_001', 'West Building Restroom L1', 'W1-RR1', 'Main restroom near West Entrance', 'restroom', 'West', 'W1', 120.5, 80.3, ARRAY['wheelchair', 'baby_changing'], true),
  ('poi_restroom_w1_002', 'West Building Family Restroom L1', 'W1-FR1', 'Family restroom with baby changing station', 'restroom_family', 'West', 'W1', 125.0, 82.0, ARRAY['wheelchair', 'baby_changing'], true),
  ('poi_food_court_w1', 'West Food Court', 'W1-FC', 'Main food court with multiple vendors', 'food_court', 'West', 'W1', 200.0, 150.0, ARRAY['wheelchair', 'water_fountain'], true),
  ('poi_starbucks_w1', 'Starbucks - West', 'W1-SB', 'Coffee and light snacks', 'restaurant', 'West', 'W1', 205.0, 145.0, ARRAY['wheelchair'], true),
  ('poi_atm_w1', 'ATM - West Lobby', 'W1-ATM', 'Chase Bank ATM', 'atm', 'West', 'W1', 50.0, 40.0, ARRAY['wheelchair'], true),
  ('poi_elevator_w1', 'West Building Elevator Bank', 'W1-EL', 'Main elevator bank serving all floors', 'elevator', 'West', 'W1', 100.0, 100.0, ARRAY['wheelchair'], true),
  ('poi_entrance_west', 'West Building Main Entrance', 'W-ENT', 'Main entrance from parking garage', 'entrance', 'West', 'W1', 20.0, 50.0, ARRAY['wheelchair'], true),
  ('poi_parking_west', 'West Parking Garage', 'P-WEST', 'Connected to West Building', 'parking', 'Campus', NULL, NULL, NULL, ARRAY['wheelchair', 'ev_charging'], true),
  ('poi_info_desk_w1', 'Information Desk - West', 'W1-INFO', 'Guest services and information', 'information', 'West', 'W1', 60.0, 55.0, ARRAY['wheelchair', 'hearing_loop'], true),
  ('poi_first_aid_w1', 'First Aid Station - West', 'W1-FA', '24/7 medical assistance', 'first_aid', 'West', 'W1', 90.0, 120.0, ARRAY['wheelchair'], true)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description;

-- ==================================================
-- HELPFUL QUERIES
-- ==================================================

-- Get active alerts
-- SELECT * FROM alerts WHERE is_active = true AND (expires_at IS NULL OR expires_at > NOW()) ORDER BY priority, created_at DESC;

-- Get upcoming events
-- SELECT * FROM events WHERE start_date > NOW() ORDER BY start_date ASC LIMIT 20;

-- Get POIs by building
-- SELECT * FROM pois WHERE building = 'West' ORDER BY floor, name;

-- Get user devices
-- SELECT u.name, u.email, d.platform, d.device_model, d.created_at
-- FROM users u
-- JOIN device_registrations d ON u.id = d.user_id;

-- ==================================================
-- CLEANUP (if needed)
-- ==================================================

-- DELETE FROM notification_preferences;
-- DELETE FROM device_registrations;
-- DELETE FROM alerts;
-- DELETE FROM events;
-- DELETE FROM pois;
-- DELETE FROM refresh_tokens;
-- DELETE FROM users;
