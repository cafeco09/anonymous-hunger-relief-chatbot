-- Migration 002: Expanded organizations (35 total)
-- Run after 001_initial_schema.sql
-- Adds organizations from Africa, Asia, Europe, Americas, and Oceania

BEGIN;

-- Additional focus areas and regions if needed
INSERT INTO focus_areas (name) VALUES
  ('food bank'), ('distribution'), ('food rescue'), ('emergency'), ('global'),
  ('nutrition'), ('school meals'), ('humanitarian'), ('waste reduction'),
  ('agricultural recovery'), ('hot meals'), ('disaster'), ('crisis'),
  ('meals'), ('packaging'), ('volunteer'), ('agriculture'), ('livestock'),
  ('sustainable'), ('food aid'), ('rescue')
ON CONFLICT (name) DO NOTHING;

INSERT INTO regions (name) VALUES
  ('united states'), ('north america'), ('global'), ('africa'), ('asia'),
  ('europe'), ('latin america'), ('south america'), ('caribbean'),
  ('india'), ('south africa'), ('nigeria'), ('kenya'), ('ghana'),
  ('cote d''ivoire'), ('ethiopia'), ('south korea'), ('hong kong'),
  ('singapore'), ('vietnam'), ('thailand'), ('germany'), ('france'),
  ('italy'), ('spain'), ('ireland'), ('united kingdom'), ('canada'),
  ('mexico'), ('argentina'), ('colombia'), ('bolivia'), ('australia'),
  ('new zealand'), ('oceania')
ON CONFLICT (name) DO NOTHING;

-- Insert new organizations (ids 11-35; 1-10 already exist from 001)
INSERT INTO organizations (name, website, public_email, type, scope, impact_summary, gender_support) VALUES
  ('Lagos Food Bank Initiative', 'https://lagosfoodbank.org/', 'info@lagosfoodbank.org', 'network', 'national-africa', 'First formal food bank in Nigeria; operates across multiple states.', 'Nutrition-focused programs for women, children, and widows.'),
  ('Food Banking Kenya', 'https://www.foodbankingkenya.org/', 'info@foodbankingkenya.org', 'network', 'national-africa', 'Mobile food banking serving vulnerable communities in Kenya.', 'Targets households with children and women-led families.'),
  ('Food for All Africa', 'https://foodforallafrica.org/', 'info@foodforallafrica.org', 'network', 'national-africa', 'Children''s feeding and emergency relief in Ghana.', 'Children''s feeding programme and support for vulnerable families.'),
  ('Banque Alimentaire Cote d''Ivoire', 'https://www.foodbanking.org/', 'info@foodbanking.org', 'network', 'national-africa', 'Community food bank recovering surplus food in Cote d''Ivoire.', 'Supports families and children through local distributions.'),
  ('It Rains Food Bank of Ethiopia', 'https://www.foodbanking.org/', 'info@foodbanking.org', 'network', 'national-africa', 'Food bank addressing hunger in Ethiopia.', 'Programs reaching children and women in food-insecure areas.'),
  ('Korea Foodbank', 'https://www.foodbank1377.org/', 'info@foodbank1377.org', 'network', 'national-asia', 'National food bank network in South Korea.', 'Supports low-income families including women and children.'),
  ('Feeding Hong Kong', 'https://www.feedinghk.org/', 'info@feedinghk.org', 'network', 'national-asia', 'Recovers surplus food for people in need in Hong Kong.', 'Distributions reach families with children and vulnerable women.'),
  ('The Food Bank Singapore', 'https://foodbank.sg/', 'info@foodbank.sg', 'network', 'national-asia', 'Sources and distributes surplus food across Singapore.', 'Supports low-income households including children.'),
  ('Foodbank Vietnam', 'https://foodbankvietnam.com/', 'info@foodbankvietnam.com', 'network', 'national-asia', 'Provides free food access and reduces waste in Vietnam.', 'Programs supporting vulnerable families and children.'),
  ('Scholars of Sustenance Thailand', 'https://www.scholarsofsustenance.org/', 'info@scholarsofsustenance.org', 'network', 'national-asia', 'Rescues surplus food for communities in Thailand.', 'Distributes to agencies serving children and families.'),
  ('Tafel Deutschland', 'https://www.tafel.de/', 'info@tafel.de', 'network', 'national-europe', 'National network of food banks in Germany rescuing surplus food.', 'Supports low-income families, children, and women.'),
  ('Federation Francaise des Banques Alimentaires', 'https://www.banquealimentaire.org/', 'info@banquealimentaire.org', 'network', 'national-europe', 'National federation of food banks across France.', 'Distributes to charities serving families and children.'),
  ('Fondazione Banco Alimentare', 'https://www.bancoalimentare.it/', 'info@bancoalimentare.it', 'network', 'national-europe', 'Italian food bank network recovering surplus food.', 'Supports organizations helping women and children.'),
  ('Federacion Espanola de Bancos de Alimentos', 'https://www.fesbal.org/', 'info@fesbal.org', 'network', 'national-europe', 'National network of food banks in Spain.', 'Programs reaching vulnerable families and children.'),
  ('FoodCloud', 'https://food.cloud/', 'info@food.cloud', 'network', 'national-europe', 'Technology-enabled food redistribution in Ireland.', 'Supports community groups serving families.'),
  ('FareShare', 'https://fareshare.org.uk/', 'info@fareshare.org.uk', 'network', 'national-europe', 'Redistributes surplus food to charities across the UK.', 'Charities often focus on families, women, and children.'),
  ('Food Banks Canada', 'https://foodbankscanada.ca/', 'info@foodbankscanada.ca', 'network', 'national-north-america', 'National network of food banks across Canada.', 'Supports households with children and women-led families.'),
  ('Red de Bancos de Alimentos de Mexico', 'https://www.bancosdealimentos.org.mx/', 'info@bancosdealimentos.org.mx', 'network', 'national-latin-america', 'National network of food banks in Mexico.', 'Programs focused on child nutrition and family support.'),
  ('Bancos de Alimentos Argentina', 'https://www.bancosdealimentos.org.ar/', 'info@bancosdealimentos.org.ar', 'network', 'national-south-america', 'Network recovering surplus food across Argentina.', 'Distributes to organizations serving children and women.'),
  ('Asociacion de Bancos de Alimentos de Colombia', 'https://www.abaco.org.co/', 'info@abaco.org.co', 'network', 'national-south-america', 'Represents 24 food banks across Colombia.', 'Strong emphasis on child nutrition and preventing malnutrition.'),
  ('Banco de Alimentos de Bolivia', 'https://www.foodbanking.org/', 'info@foodbanking.org', 'network', 'national-south-america', 'Food bank recovering surplus food in Bolivia.', 'Supports vulnerable families and children.'),
  ('Foodbank Australia', 'https://www.foodbank.org.au/', 'info@foodbank.org.au', 'network', 'national-oceania', 'Largest hunger-relief charity in Australia providing millions of meals.', 'Supports families with children and vulnerable women.'),
  ('OzHarvest', 'https://www.ozharvest.org/', 'info@ozharvest.org', 'rescue', 'national-oceania', 'Rescues surplus food and delivers it to charities across Australia.', 'Partners include organizations supporting women and children.'),
  ('Kaibosh', 'https://www.kaibosh.org.nz/', 'info@kaibosh.org.nz', 'rescue', 'national-oceania', 'First food rescue organization in New Zealand.', 'Links surplus food to community groups supporting vulnerable people.'),
  ('New Zealand Food Network', 'https://www.nzfoodnetwork.org.nz/', 'info@nzfoodnetwork.org.nz', 'network', 'national-oceania', 'National network redistributing surplus food in New Zealand.', 'Supports food-insecure households including families with children.')
ON CONFLICT DO NOTHING;

COMMIT;

-- Note: Link focus areas and regions via application logic or a follow-up script.
-- The v_active_organizations view from 001 will automatically include the new rows.
