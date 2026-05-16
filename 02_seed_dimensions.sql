-- ============================================================
-- FILE: 02_seed_dimensions.sql
-- DESC: Seed realistic dimension data for all lookup tables
-- ============================================================

-- ─── dim_district ──────────────────────────────────────────
INSERT INTO dim_district VALUES
(1,  'Nashik',      'Nashik',     'Western Ghats',    700.5, 42.3, 19, 87,  34),
(2,  'Pune',        'Pune',       'Deccan Plateau',   710.2, 38.1, 14, 102, 41),
(3,  'Solapur',     'Pune',       'Deccan Plateau',   490.8, 28.6,  9,  38, 18),
(4,  'Sangli',      'Pune',       'Deccan Plateau',   520.3, 61.2, 11,  56, 22),
(5,  'Kolhapur',    'Pune',       'Western Ghats',    860.4, 55.8, 12,  71, 29),
(6,  'Satara',      'Pune',       'Western Ghats',    750.1, 49.3, 10,  44, 19),
(7,  'Ahmednagar',  'Nashik',     'Deccan Plateau',   580.6, 34.7, 16,  48, 26),
(8,  'Jalgaon',     'Nashik',     'Deccan Plateau',   620.9, 46.5, 13,  62, 24),
(9,  'Dhule',       'Nashik',     'Deccan Plateau',   540.2, 22.1,  7,  18, 11),
(10, 'Nandurbar',   'Nashik',     'Western Ghats',    890.3, 18.4,  6,  12,  8),
(11, 'Aurangabad',  'Aurangabad', 'Marathwada',       670.5, 31.2, 11,  41, 20),
(12, 'Beed',        'Aurangabad', 'Marathwada',       560.8, 24.8,  8,  22, 14),
(13, 'Latur',       'Aurangabad', 'Marathwada',       580.4, 26.3,  9,  28, 16),
(14, 'Osmanabad',   'Aurangabad', 'Marathwada',       540.7, 21.9,  7,  19, 12),
(15, 'Amravati',    'Amravati',   'Vidarbha',         860.2, 29.6, 10,  34, 17),
(16, 'Yavatmal',    'Amravati',   'Vidarbha',         890.5, 25.3,  9,  21, 13),
(17, 'Buldhana',    'Amravati',   'Vidarbha',         750.3, 22.8,  8,  18, 11),
(18, 'Nagpur',      'Nagpur',     'Vidarbha',         980.4, 35.7, 12,  58, 23),
(19, 'Wardha',      'Nagpur',     'Vidarbha',         870.6, 27.4,  7,  24, 14),
(20, 'Ratnagiri',   'Konkan',     'Western Ghats',   2800.1, 12.3,  6,  31, 15);

-- ─── dim_crop ─────────────────────────────────────────────
INSERT INTO dim_crop VALUES
(1,  'Grapes',             'Fruit',     'Vine Fruit',    'Y', 14,  'Y', 'N'),
(2,  'Pomegranate',        'Fruit',     'Tropical',      'Y', 21,  'Y', 'N'),
(3,  'Onion',              'Vegetable', 'Bulb',          'Y', 90,  'N', 'Y'),
(4,  'Tomato',             'Vegetable', 'Solanaceous',   'Y',  7,  'N', 'N'),
(5,  'Banana',             'Fruit',     'Tropical',      'Y', 14,  'N', 'N'),
(6,  'Mango',              'Fruit',     'Tropical',      'Y', 21,  'Y', 'N'),
(7,  'Turmeric',           'Spice',     'Rhizome',       'N', 730, 'N', 'Y'),
(8,  'Chilli',             'Spice',     'Capsicum',      'N', 365, 'N', 'Y'),
(9,  'Soybean',            'Cash Crop', 'Oilseed',       'N', 365, 'N', 'Y'),
(10, 'Cotton',             'Cash Crop', 'Fibre',         'N', 365, 'N', 'Y'),
(11, 'Strawberry',         'Fruit',     'Berry',         'Y',  3,  'N', 'N'),
(12, 'Custard Apple',      'Fruit',     'Tropical',      'Y',  5,  'Y', 'N'),
(13, 'Kokum',              'Fruit',     'Tropical',      'Y', 14,  'Y', 'N'),
(14, 'Sweet Lime',         'Fruit',     'Citrus',        'Y', 30,  'N', 'N'),
(15, 'Capsicum',           'Vegetable', 'Solanaceous',   'Y', 14,  'N', 'N'),
(16, 'Bitter Gourd',       'Vegetable', 'Cucurbit',      'Y',  7,  'N', 'N'),
(17, 'Alphonso Mango',     'Fruit',     'Tropical',      'Y', 21,  'Y', 'N'),
(18, 'Nagpur Orange',      'Fruit',     'Citrus',        'Y', 21,  'Y', 'N');

-- ─── dim_buyer ────────────────────────────────────────────
INSERT INTO dim_buyer VALUES
(1,  'Global Agri Exports Ltd',  'Exporter',   'United Arab Emirates', 'Y', 'Mumbai',   'APEDA'),
(2,  'FreshLink Netherlands',    'Exporter',   'Netherlands',          'Y', 'Amsterdam', 'GlobalGAP'),
(3,  'Gulf Food Traders FZCO',   'Exporter',   'Qatar',                'Y', 'Doha',      'APEDA'),
(4,  'Sahyadri Farms FPO',       'FPO',        NULL,                   'N', 'Nashik',    'Organic,APEDA'),
(5,  'Reliance Retail',          'Retailer',   NULL,                   'N', 'Mumbai',    'FSSAI'),
(6,  'BigBasket',                'Retailer',   NULL,                   'N', 'Bangalore', 'FSSAI'),
(7,  'UK Specialty Foods Ltd',   'Exporter',   'United Kingdom',       'Y', 'London',    'GlobalGAP'),
(8,  'Spiceworld Singapore',     'Exporter',   'Singapore',            'Y', 'Singapore', 'APEDA'),
(9,  'Maharashtra Agro Proc.',   'Processor',  NULL,                   'N', 'Pune',      'FSSAI'),
(10, 'Deccan Traders Pvt Ltd',   'Trader',     NULL,                   'N', 'Nashik',    'None'),
(11, 'Japan Fresh Imports KK',   'Exporter',   'Japan',                'Y', 'Tokyo',     'GlobalGAP,JAS'),
(12, 'Saudi ARASCO',             'Exporter',   'Saudi Arabia',         'Y', 'Riyadh',    'APEDA'),
(13, 'US Gourmet Imports Inc',   'Exporter',   'United States',        'Y', 'New York',  'USDA Organic');

-- ─── dim_barrier_type ─────────────────────────────────────
INSERT INTO dim_barrier_type VALUES
(1,  'Lack of cold chain infrastructure',   'Structural',   'High'),
(2,  'High transport cost to port',          'Logistical',   'High'),
(3,  'APMC levy and middlemen margin',       'Regulatory',   'High'),
(4,  'Quality/grading standard non-compliance', 'Structural','High'),
(5,  'Phytosanitary certification delays',   'Regulatory',   'High'),
(6,  'Limited access to export credit',      'Financial',    'Medium'),
(7,  'Price volatility / market risk',       'Market Access','Medium'),
(8,  'Low awareness of APEDA schemes',       'Structural',   'Medium'),
(9,  'Pack house facility shortage',         'Structural',   'Medium'),
(10, 'Currency/exchange rate risk',          'Financial',    'Low'),
(11, 'Foreign market standard ignorance',    'Market Access','Medium'),
(12, 'Fragmented land holding',             'Structural',   'High'),
(13, 'Contract farming unavailability',      'Market Access','Medium'),
(14, 'Digital/e-NAM adoption gap',           'Structural',   'Low'),
(15, 'Post-harvest loss (lack of processing)','Structural',  'High');
