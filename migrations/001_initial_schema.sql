-- Full SQL migration script
-- Anonymous Hunger Relief Matching System
-- PostgreSQL 14+
-- Run in order. Safe to re-run with IF NOT EXISTS patterns.

BEGIN;

-- =============================================================================
-- 1. Extensions
-- =============================================================================
CREATE EXTENSION IF NOT EXISTS "pgcrypto";   -- for gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS "citext";     -- case-insensitive text

-- =============================================================================
-- 2. Reference / lookup tables
-- =============================================================================
CREATE TABLE IF NOT EXISTS focus_areas (
  id          SERIAL PRIMARY KEY,
  name        CITEXT UNIQUE NOT NULL,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS regions (
  id          SERIAL PRIMARY KEY,
  name        CITEXT UNIQUE NOT NULL,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- 3. Core organizations table
-- =============================================================================
CREATE TABLE IF NOT EXISTS organizations (
  id               SERIAL PRIMARY KEY,
  name             TEXT NOT NULL,
  website          TEXT,
  public_email     TEXT,
  type             TEXT,                    -- network, emergency, nutrition, agriculture, etc.
  scope            TEXT,                    -- global, national-us, regional, etc.
  impact_summary   TEXT,
  gender_support   TEXT,
  is_active        BOOLEAN DEFAULT TRUE,
  created_at       TIMESTAMPTZ DEFAULT NOW(),
  updated_at       TIMESTAMPTZ DEFAULT NOW()
);

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_organizations_updated_at ON organizations;
CREATE TRIGGER trg_organizations_updated_at
  BEFORE UPDATE ON organizations
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =============================================================================
-- 4. Many-to-many relationships
-- =============================================================================
CREATE TABLE IF NOT EXISTS organization_focus (
  organization_id INT NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  focus_area_id   INT NOT NULL REFERENCES focus_areas(id) ON DELETE CASCADE,
  PRIMARY KEY (organization_id, focus_area_id)
);

CREATE TABLE IF NOT EXISTS organization_regions (
  organization_id INT NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  region_id       INT NOT NULL REFERENCES regions(id) ON DELETE CASCADE,
  PRIMARY KEY (organization_id, region_id)
);

-- =============================================================================
-- 5. Matching sessions (anonymous by default)
-- =============================================================================
CREATE TABLE IF NOT EXISTS matching_sessions (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  query_text       TEXT NOT NULL,
  matched_org_id   INT REFERENCES organizations(id) ON DELETE SET NULL,
  match_score      NUMERIC(8,2),
  revealed         BOOLEAN DEFAULT FALSE,
  created_at       TIMESTAMPTZ DEFAULT NOW(),
  expires_at       TIMESTAMPTZ
);

-- =============================================================================
-- 6. Donation intents
-- =============================================================================
CREATE TABLE IF NOT EXISTS donation_intents (
  id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  matching_session_id  UUID REFERENCES matching_sessions(id) ON DELETE SET NULL,
  organization_id      INT REFERENCES organizations(id) ON DELETE SET NULL,
  amount_usd           NUMERIC(12,2) NOT NULL CHECK (amount_usd > 0),
  status               TEXT DEFAULT 'intent'
                       CHECK (status IN ('intent', 'emailed', 'paid', 'cancelled')),
  created_at           TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- 7. Interest emails (no donor identity stored by default)
-- =============================================================================
CREATE TABLE IF NOT EXISTS interest_emails (
  id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  matching_session_id  UUID REFERENCES matching_sessions(id) ON DELETE SET NULL,
  organization_id      INT REFERENCES organizations(id) ON DELETE SET NULL,
  amount_usd           NUMERIC(12,2),
  sent_at              TIMESTAMPTZ DEFAULT NOW(),
  notes                TEXT
);

-- =============================================================================
-- 8. Optional donor profiles (only created on explicit opt-in)
-- =============================================================================
CREATE TABLE IF NOT EXISTS donor_profiles (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email        CITEXT UNIQUE,
  preferences  JSONB DEFAULT '{}',
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS session_donor_links (
  matching_session_id UUID PRIMARY KEY REFERENCES matching_sessions(id) ON DELETE CASCADE,
  donor_id            UUID NOT NULL REFERENCES donor_profiles(id) ON DELETE CASCADE,
  linked_at           TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- 9. Indexes
-- =============================================================================
CREATE INDEX IF NOT EXISTS idx_organizations_active
  ON organizations(is_active) WHERE is_active = TRUE;

CREATE INDEX IF NOT EXISTS idx_org_focus_focus
  ON organization_focus(focus_area_id);

CREATE INDEX IF NOT EXISTS idx_org_regions_region
  ON organization_regions(region_id);

CREATE INDEX IF NOT EXISTS idx_matching_sessions_created
  ON matching_sessions(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_matching_sessions_org
  ON matching_sessions(matched_org_id);

CREATE INDEX IF NOT EXISTS idx_donation_intents_org
  ON donation_intents(organization_id);

CREATE INDEX IF NOT EXISTS idx_donation_intents_session
  ON donation_intents(matching_session_id);

CREATE INDEX IF NOT EXISTS idx_interest_emails_org
  ON interest_emails(organization_id);

-- =============================================================================
-- 10. Seed data (from current data.json)
-- =============================================================================

-- Focus areas
INSERT INTO focus_areas (name) VALUES
  ('food bank'),
  ('distribution'),
  ('food rescue'),
  ('emergency'),
  ('global'),
  ('nutrition'),
  ('school meals'),
  ('humanitarian'),
  ('waste reduction'),
  ('agricultural recovery'),
  ('hot meals'),
  ('disaster'),
  ('crisis'),
  ('chefs'),
  ('malnutrition'),
  ('treatment'),
  ('water'),
  ('sanitation'),
  ('meals'),
  ('packaging'),
  ('volunteer'),
  ('agriculture'),
  ('livestock'),
  ('sustainable'),
  ('long-term'),
  ('farming'),
  ('food aid'),
  ('housing'),
  ('rescue')
ON CONFLICT (name) DO NOTHING;

-- Regions
INSERT INTO regions (name) VALUES
  ('united states'),
  ('us'),
  ('america'),
  ('north america'),
  ('global'),
  ('worldwide'),
  ('africa'),
  ('asia'),
  ('middle east'),
  ('latin america'),
  ('crisis'),
  ('conflict'),
  ('europe'),
  ('50 countries'),
  ('disaster'),
  ('haiti'),
  ('ukraine'),
  ('gaza'),
  ('caribbean'),
  ('india'),
  ('south asia'),
  ('south africa'),
  ('jamaica')
ON CONFLICT (name) DO NOTHING;

-- Organizations
INSERT INTO organizations (name, website, public_email, type, scope, impact_summary, gender_support) VALUES
  (
    'Feeding America',
    'https://www.feedingamerica.org/',
    'info@feedingamerica.org',
    'network',
    'national-us',
    'Nationwide network of 200+ food banks and 60,000+ programs distributing billions of meals annually in the US.',
    'Supports families with children through food banks and school meal partnerships. Many programs prioritize households with kids and work with women-led community partners.'
  ),
  (
    'World Food Programme (WFP)',
    'https://www.wfp.org/',
    'community@wfp.org',
    'international',
    'global',
    'World''s largest humanitarian food assistance organization. Supports over 100 million people yearly with emergency aid, nutrition, and resilience programs across dozens of countries.',
    'Runs large-scale school feeding programs that help girls stay in school. Provides specialized nutrition support for pregnant and breastfeeding women and treatment for malnourished children, especially girls.'
  ),
  (
    'The Global FoodBanking Network (GFN)',
    'https://www.foodbanking.org/',
    'info@foodbanking.org',
    'network',
    'global',
    'Coordinates community-led food banks in 50+ countries. Served ~2 billion meals to 40+ million people while diverting hundreds of millions of kg of food from waste.',
    'Member food banks often prioritize distributions to women-headed households and programs serving children. Partners with local groups that focus on girls'' nutrition and family food security.'
  ),
  (
    'World Central Kitchen (WCK)',
    'https://wck.org/',
    'donations@wck.org',
    'emergency',
    'global',
    'Rapid-response chef-prepared meals. Has served hundreds of millions of meals in 50+ countries during disasters and humanitarian crises.',
    'Provides hot meals to entire communities in crises, including women and girls. Works with local women cooks and prioritizes feeding families with children in disaster zones.'
  ),
  (
    'Action Against Hunger',
    'https://www.actionagainsthunger.org/',
    'info@actionagainsthunger.org',
    'nutrition',
    'global',
    'Reaches 20+ million people yearly. Treats hundreds of thousands of malnourished children and addresses root causes of hunger.',
    'Specializes in treating severe acute malnutrition in children (with high focus on girls) and provides nutrition programs for pregnant and breastfeeding women. Runs community-based care that reaches adolescent girls.'
  ),
  (
    'Rise Against Hunger',
    'https://www.riseagainsthunger.org/',
    'info@riseagainsthunger.org',
    'meals',
    'global',
    'Packages and distributes tens of millions of meals annually through volunteer events and partner networks worldwide.',
    'Meals are distributed through partners that often run school feeding and community programs serving girls and women. Supports nutrition for children in partner countries.'
  ),
  (
    'Heifer International',
    'https://www.heifer.org/',
    'info@heifer.org',
    'agriculture',
    'global',
    'Provides livestock, training, and sustainable agriculture support to help families achieve long-term food security and self-reliance.',
    'Strong focus on women farmers. Provides livestock and training to women so they can improve household nutrition and income, which particularly benefits girls in the family.'
  ),
  (
    'Food for the Poor',
    'https://www.foodforthepoor.org/',
    'info@foodforthepoor.org',
    'aid',
    'regional',
    'Delivers food, housing, and development aid primarily in the Caribbean and Latin America, reaching millions with meals and basic support.',
    'Provides food aid and support to families, with many programs reaching women and children. Supports school and community feeding that helps girls.'
  ),
  (
    'India FoodBanking Network',
    'https://www.indiafoodbanking.org/',
    'info@indiafoodbanking.org',
    'network',
    'national-india',
    'Network of food banks across India recovering surplus food and distributing it to communities facing hunger.',
    'Distributes recovered food to communities, including programs focused on children and women-headed households in India.'
  ),
  (
    'FoodForward South Africa',
    'https://foodforwardsa.org/',
    'info@foodforwardsa.org',
    'network',
    'national-africa',
    'South Africa''s largest food bank network, recovering and redistributing surplus food to reduce hunger and waste.',
    'Redistributes surplus food to community organizations that serve vulnerable groups, including women and children in South Africa.'
  );

-- Link focus areas
INSERT INTO organization_focus (organization_id, focus_area_id)
SELECT o.id, f.id
FROM organizations o
CROSS JOIN focus_areas f
WHERE (o.name = 'Feeding America' AND f.name IN ('food bank', 'distribution', 'food rescue'))
   OR (o.name = 'World Food Programme (WFP)' AND f.name IN ('emergency', 'global', 'nutrition', 'school meals', 'humanitarian'))
   OR (o.name = 'The Global FoodBanking Network (GFN)' AND f.name IN ('food bank', 'global', 'waste reduction', 'agricultural recovery'))
   OR (o.name = 'World Central Kitchen (WCK)' AND f.name IN ('emergency', 'hot meals', 'disaster', 'crisis', 'chefs'))
   OR (o.name = 'Action Against Hunger' AND f.name IN ('nutrition', 'malnutrition', 'treatment', 'global', 'water', 'sanitation'))
   OR (o.name = 'Rise Against Hunger' AND f.name IN ('meals', 'packaging', 'global', 'volunteer'))
   OR (o.name = 'Heifer International' AND f.name IN ('agriculture', 'livestock', 'sustainable', 'long-term', 'farming'))
   OR (o.name = 'Food for the Poor' AND f.name IN ('food aid', 'housing', 'global'))
   OR (o.name = 'India FoodBanking Network' AND f.name IN ('food bank', 'rescue'))
   OR (o.name = 'FoodForward South Africa' AND f.name IN ('food bank', 'rescue', 'distribution'))
ON CONFLICT DO NOTHING;

-- Link regions
INSERT INTO organization_regions (organization_id, region_id)
SELECT o.id, r.id
FROM organizations o
CROSS JOIN regions r
WHERE (o.name = 'Feeding America' AND r.name IN ('united states', 'us', 'america', 'north america'))
   OR (o.name = 'World Food Programme (WFP)' AND r.name IN ('global', 'worldwide', 'africa', 'asia', 'middle east', 'latin america', 'crisis', 'conflict'))
   OR (o.name = 'The Global FoodBanking Network (GFN)' AND r.name IN ('global', 'africa', 'asia', 'latin america', 'europe', '50 countries', 'worldwide'))
   OR (o.name = 'World Central Kitchen (WCK)' AND r.name IN ('global', 'worldwide', 'disaster', 'crisis', 'haiti', 'ukraine', 'gaza', 'caribbean', 'latin america'))
   OR (o.name = 'Action Against Hunger' AND r.name IN ('global', 'africa', 'asia', 'middle east', 'latin america', '50 countries'))
   OR (o.name = 'Rise Against Hunger' AND r.name IN ('global', 'worldwide', 'africa', 'asia', 'latin america'))
   OR (o.name = 'Heifer International' AND r.name IN ('global', 'africa', 'asia', 'latin america', 'worldwide'))
   OR (o.name = 'Food for the Poor' AND r.name IN ('caribbean', 'latin america', 'haiti', 'jamaica', 'global'))
   OR (o.name = 'India FoodBanking Network' AND r.name IN ('india', 'asia', 'south asia'))
   OR (o.name = 'FoodForward South Africa' AND r.name IN ('south africa', 'africa'))
ON CONFLICT DO NOTHING;

COMMIT;

-- =============================================================================
-- Useful view
-- =============================================================================
CREATE OR REPLACE VIEW v_active_organizations AS
SELECT
  o.id,
  o.name,
  o.website,
  o.public_email,
  o.type,
  o.scope,
  o.impact_summary,
  o.gender_support,
  ARRAY_AGG(DISTINCT f.name) FILTER (WHERE f.name IS NOT NULL) AS focus_areas,
  ARRAY_AGG(DISTINCT r.name) FILTER (WHERE r.name IS NOT NULL) AS regions
FROM organizations o
LEFT JOIN organization_focus ofa ON ofa.organization_id = o.id
LEFT JOIN focus_areas f ON f.id = ofa.focus_area_id
LEFT JOIN organization_regions org_r ON org_r.organization_id = o.id
LEFT JOIN regions r ON r.id = org_r.region_id
WHERE o.is_active = TRUE
GROUP BY o.id;
