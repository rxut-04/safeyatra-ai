-- Smart Tourist Safety Monitoring & Incident Response System
-- PostgreSQL (Neon) Schema matching UML Class Diagram (Fig 8.4)

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Users (Tourist, PoliceOfficer, Admin)
CREATE TABLE IF NOT EXISTS tourist_users (
  user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  email TEXT UNIQUE,
  phone_number TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'tourist' CHECK (role IN ('tourist', 'police', 'admin')),
  digital_id TEXT UNIQUE,
  nationality TEXT DEFAULT 'Indian',
  badge_no TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Emergency Contacts
CREATE TABLE IF NOT EXISTS emergency_contacts (
  contact_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES tourist_users(user_id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  relation TEXT DEFAULT 'Family',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Trips
CREATE TABLE IF NOT EXISTS trips (
  trip_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES tourist_users(user_id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  start_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  end_date TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'completed'))
);

-- 4. Location Updates
CREATE TABLE IF NOT EXISTS location_updates (
  update_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  trip_id UUID REFERENCES trips(trip_id) ON DELETE CASCADE,
  user_id UUID REFERENCES tourist_users(user_id) ON DELETE CASCADE,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  speed_mps DOUBLE PRECISION DEFAULT 0,
  risk_score INTEGER DEFAULT 0,
  recorded_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. GeoFence Zones
CREATE TABLE IF NOT EXISTS geofence_zones (
  zone_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  zone_type TEXT NOT NULL CHECK (zone_type IN ('safe', 'restricted', 'danger')),
  risk_level INTEGER NOT NULL DEFAULT 1 CHECK (risk_level BETWEEN 1 AND 5),
  center_lat DOUBLE PRECISION NOT NULL,
  center_lng DOUBLE PRECISION NOT NULL,
  radius_meters DOUBLE PRECISION NOT NULL DEFAULT 300,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. Incidents (Red / Yellow / Green)
CREATE TABLE IF NOT EXISTS incidents (
  incident_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES tourist_users(user_id) ON DELETE SET NULL,
  tourist_name TEXT NOT NULL,
  digital_id TEXT,
  severity TEXT NOT NULL CHECK (severity IN ('red', 'yellow', 'green')),
  category TEXT NOT NULL,
  description TEXT,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  audio_note_path TEXT,
  video_path TEXT,
  risk_score INTEGER DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'dispatched', 'resolved')),
  assigned_officer_badge TEXT,
  blockchain_hash TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. Tamper-Proof Blockchain Hash-Chain Ledger
CREATE TABLE IF NOT EXISTS blockchain_ledger (
  block_index INTEGER PRIMARY KEY,
  record_type TEXT NOT NULL CHECK (record_type IN ('digital_id', 'incident_create', 'incident_update', 'incident_close')),
  entity_id TEXT NOT NULL,
  payload_hash TEXT NOT NULL,
  previous_hash TEXT NOT NULL,
  block_hash TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_incidents_status ON incidents(status);
CREATE INDEX IF NOT EXISTS idx_incidents_severity ON incidents(severity);
CREATE INDEX IF NOT EXISTS idx_location_updates_user ON location_updates(user_id, recorded_at DESC);
