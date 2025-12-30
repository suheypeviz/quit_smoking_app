CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    user_name VARCHAR(100) NOT NULL,
    quit_date TIMESTAMP, -- Changed from DATE to TIMESTAMP to match app logic
    password_hash VARCHAR(255),
    refresh_token_hash VARCHAR(255),
    token_revoked_at TIMESTAMP,
    cigarettes_per_day INTEGER DEFAULT 0,
    financial_tracking_json TEXT,
    profile_picture_url VARCHAR(500)
);

CREATE TABLE quotes (
    quote_id VARCHAR(50) PRIMARY KEY, -- Maps to "id" (e.g., "q_101")
    text TEXT NOT NULL,
    author VARCHAR(100),
    
    -- "tags" is a simple list of strings, so we use a Text Array
    tags TEXT[]
);

INSERT INTO quotes (quote_id, text, author, tags) VALUES
('q_101', 'The secret of getting ahead is getting started.', 'Mark Twain', ARRAY['start', 'momentum']),
('q_102', 'It does not matter how slowly you go as long as you do not stop.', 'Confucius', ARRAY['persistence', 'patience']),
('q_103', 'He who has a why to live can bear almost any how.', 'Friedrich Nietzsche', ARRAY['purpose', 'strength']),
('q_104', 'Well begun is half done.', 'Aristotle', ARRAY['beginning', 'progress']),
('q_105', 'The happiness of your life depends upon the quality of your thoughts.', 'Marcus Aurelius', ARRAY['mindset', 'mental']),
('q_106', 'We suffer more often in imagination than in reality.', 'Seneca', ARRAY['anxiety', 'perspective']),
('q_107', 'Do what you can, with what you have, where you are.', 'Theodore Roosevelt', ARRAY['action', 'self-efficacy']),
('q_108', 'You may have to fight a battle more than once to win it.', 'Margaret Thatcher', ARRAY['resilience', 'relapse-awareness']),
('q_109', 'The best way out is always through.', 'Robert Frost', ARRAY['endurance', 'cravings']),
('q_110', 'What we do now echoes in eternity.', 'Marcus Aurelius', ARRAY['long-term', 'future']),
('q_111', 'Success is the sum of small efforts repeated day in and day out.', 'Robert Collier', ARRAY['habits', 'daily']),
('q_112', 'Knowing yourself is the beginning of all wisdom.', 'Aristotle', ARRAY['self-awareness', 'growth']),
('q_113', 'Man conquers the world by conquering himself.', 'Zeno of Citium', ARRAY['self-control', 'stoicism']),
('q_114', 'Freedom is the only worthy goal in life. It is won by disregarding things that lie beyond our control.', 'Epictetus', ARRAY['freedom', 'control']),
('q_115', 'It always seems impossible until it’s done.', 'Nelson Mandela', ARRAY['hope', 'achievement']),
('q_116', 'You become what you give your attention to.', 'Epictetus', ARRAY['focus', 'mindfulness']),
('q_117', 'The first step toward change is awareness.', 'Carl Jung', ARRAY['change', 'awareness']),
('q_118', 'Energy and persistence conquer all things.', 'Benjamin Franklin', ARRAY['energy', 'persistence']),
('q_119', 'No man is free who is not master of himself.', 'Epictetus', ARRAY['freedom', 'self-mastery']),
('q_120', 'The journey of a thousand miles begins with a single step.', 'Lao Tzu', ARRAY['journey', 'beginning']);

CREATE TABLE health_insights (
    insight_id VARCHAR(50) PRIMARY KEY, -- Maps to "id" (e.g., "rec_oxygen_levels")
    title VARCHAR(255) NOT NULL,
    subtitle TEXT,
    hero_image_key VARCHAR(100),
    
    -- "categoryIds" is a list of strings, so we use a Text Array
    category_ids TEXT[], 

    -- "science" is a list of strings, so we use a Text Array
    science TEXT[],

    -- "timeline" is a complex list of objects, so we use JSONB
    timeline JSONB,

    -- "evidenceLinks" is a complex list of objects, so we use JSONB
    evidence_links JSONB
);

INSERT INTO health_insights (insight_id, title, subtitle, hero_image_key, category_ids, science, timeline, evidence_links) VALUES
(
    'rec_oxygen_levels',
    'Oxygen Levels Normalize',
    'Blood oxygen levels recover as carbon monoxide clears.',
    'lungs_green',
    ARRAY['lungs', 'sleep', 'physical'],
    ARRAY['Carbon monoxide from cigarette smoke binds to hemoglobin more strongly than oxygen.', 'After quitting, carbon monoxide levels fall, allowing oxygen transport to return to normal.'],
    '[{"label": "Blood oxygen levels begin returning to normal.", "afterHours": 8}, {"label": "Carbon monoxide levels drop significantly.", "afterHours": 12}]'::jsonb,
    '[{"url": "https://www.who.int/news-room/questions-and-answers/item/tobacco-health-benefits-of-smoking-cessation", "title": "WHO – Health benefits of smoking cessation", "publisher": "World Health Organization"}, {"url": "https://www.cdc.gov/tobacco/about/benefits-of-quitting.html", "title": "CDC – Benefits of Quitting Smoking", "publisher": "CDC"}]'::jsonb
),
(
    'rec_heart_rate',
    'Heart Rate & Blood Pressure Drop',
    'Immediate cardiovascular relief after quitting.',
    'heart_dark',
    ARRAY['heart', 'physical'],
    ARRAY['Nicotine stimulates the cardiovascular system, increasing heart rate and blood pressure.', 'When nicotine intake stops, cardiovascular strain decreases rapidly.'],
    '[{"label": "Heart rate and blood pressure begin to drop.", "afterMinutes": 20}]'::jsonb,
    '[{"url": "https://www.who.int/news-room/questions-and-answers/item/tobacco-health-benefits-of-smoking-cessation", "title": "WHO – Health benefits of smoking cessation", "publisher": "World Health Organization"}, {"url": "https://www.heart.org/en/healthy-living/healthy-lifestyle/quit-smoking-tobacco/the-benefits-of-quitting-smoking-now", "title": "American Heart Association – Benefits of quitting smoking", "publisher": "American Heart Association"}]'::jsonb
),
(
    'rec_nicotine_withdrawal',
    'Nicotine Withdrawal Peaks',
    'Your body adapts to life without nicotine.',
    'brain',
    ARRAY['mood', 'physical'],
    ARRAY['Nicotine leaves the bloodstream within hours after quitting.', 'Withdrawal symptoms peak as the brain adjusts its dopamine response.'],
    '[{"label": "Nicotine levels drop sharply.", "afterHours": 24}, {"label": "Withdrawal symptoms often peak.", "afterHours": 72}]'::jsonb,
    '[{"url": "https://www.cdc.gov/tobacco/campaign/tips/quit-smoking/withdrawal.html", "title": "CDC – Nicotine withdrawal", "publisher": "CDC"}, {"url": "https://www.nhs.uk/live-well/quit-smoking/stop-smoking-withdrawal-symptoms/", "title": "NHS – Stop smoking withdrawal symptoms", "publisher": "NHS"}]'::jsonb
),
(
    'rec_taste_smell',
    'Taste & Smell Improve',
    'Sensory nerves begin healing.',
    'taste',
    ARRAY['physical'],
    ARRAY['Smoking dulls sensory receptors in the nose and mouth.', 'Once smoking stops, nerve endings begin to recover sensitivity.'],
    '[{"label": "Taste and smell begin to improve.", "afterDays": 2}, {"label": "Noticeable sensory improvements for many people.", "afterDays": 14}]'::jsonb,
    '[{"url": "https://www.nhs.uk/live-well/quit-smoking/what-happens-when-you-stop-smoking/", "title": "NHS – What happens when you stop smoking", "publisher": "NHS"}]'::jsonb
),
(
    'rec_lung_function',
    'Lung Function Improves',
    'Breathing becomes easier as inflammation decreases.',
    'lungs',
    ARRAY['lungs', 'physical'],
    ARRAY['Smoking inflames airways and damages lung tissue.', 'After quitting, lung function gradually improves as inflammation subsides.'],
    '[{"label": "Breathing becomes easier.", "afterWeeks": 2}, {"label": "Lung function improves significantly.", "afterWeeks": 12}]'::jsonb,
    '[{"url": "https://www.who.int/news-room/questions-and-answers/item/tobacco-health-benefits-of-smoking-cessation", "title": "WHO – Health benefits of smoking cessation", "publisher": "World Health Organization"}]'::jsonb
),
(
    'rec_circulation',
    'Circulation Improves',
    'Blood flow increases throughout the body.',
    'circulation',
    ARRAY['heart', 'physical'],
    ARRAY['Smoking damages blood vessels and reduces circulation.', 'Quitting allows blood vessels to regain flexibility and function.'],
    '[{"label": "Circulation begins improving.", "afterWeeks": 2}, {"label": "Circulation improves significantly.", "afterWeeks": 12}]'::jsonb,
    '[{"url": "https://www.cdc.gov/tobacco/about/benefits-of-quitting.html", "title": "CDC – Benefits of Quitting Smoking", "publisher": "CDC"}]'::jsonb
),
(
    'rec_sleep_quality',
    'Sleep Quality Improves',
    'Deeper, more restorative sleep cycles return.',
    'sleep',
    ARRAY['sleep', 'mood'],
    ARRAY['Nicotine disrupts REM sleep and increases nighttime awakenings.', 'Quitting helps restore normal sleep architecture.'],
    '[{"label": "Sleep disruptions begin to lessen.", "afterDays": 3}, {"label": "REM sleep improves for many people.", "afterWeeks": 2}]'::jsonb,
    '[{"url": "https://www.sleepfoundation.org/nutrition/nicotine-and-sleep", "title": "Sleep Foundation – Nicotine and sleep", "publisher": "Sleep Foundation"}]'::jsonb
),
(
    'rec_anxiety_cravings',
    'Anxiety vs. Cravings',
    'Understanding emotional recovery.',
    'mood',
    ARRAY['mood'],
    ARRAY['Nicotine withdrawal can temporarily increase anxiety.', 'Over time, baseline stress levels often decrease after quitting.'],
    '[{"label": "Cravings peak then begin to decline.", "afterDays": 3}, {"label": "Mood stability improves.", "afterWeeks": 4}]'::jsonb,
    '[{"url": "https://www.cdc.gov/tobacco/campaign/tips/quit-smoking/mental-health.html", "title": "CDC – Mental health and smoking cessation", "publisher": "CDC"}]'::jsonb
),
(
    'rec_energy_levels',
    'Energy Levels Increase',
    'Better oxygen delivery boosts stamina.',
    'energy',
    ARRAY['physical'],
    ARRAY['Improved circulation and oxygenation increase overall energy.', 'Daily activities may feel less exhausting.'],
    '[{"label": "Energy levels begin improving.", "afterWeeks": 2}, {"label": "Sustained stamina increase.", "afterWeeks": 8}]'::jsonb,
    '[{"url": "https://www.cancer.org/healthy/stay-away-from-tobacco/guide-quitting-smoking.html", "title": "American Cancer Society – Guide to quitting smoking", "publisher": "American Cancer Society"}]'::jsonb
),
(
    'rec_long_term_health',
    'Long-Term Disease Risk Drops',
    'Your body continues healing for years.',
    'shield',
    ARRAY['heart', 'lungs'],
    ARRAY['Quitting smoking reduces long-term risk of heart disease, stroke, and cancer.', 'Risk continues to decrease the longer you remain smoke-free.'],
    '[{"label": "Heart disease risk drops significantly.", "afterYears": 1}, {"label": "Stroke risk approaches that of a non-smoker.", "afterYears": 5}]'::jsonb,
    '[{"url": "https://www.cdc.gov/tobacco/data_statistics/fact_sheets/cessation/quitting/", "title": "CDC – Health effects of quitting smoking", "publisher": "CDC"}]'::jsonb
);

CREATE TABLE categories (
    category_id VARCHAR(50) PRIMARY KEY, -- Maps to "id" (e.g., "lungs")
    label VARCHAR(100) NOT NULL,         -- Maps to "label" (e.g., "Lungs")
    icon_name VARCHAR(50)                -- Maps to "icon" (e.g., "pulmonology")
);

INSERT INTO categories (category_id, label, icon_name) VALUES
    ('all', 'All', 'grid_view'),
    ('lungs', 'Lungs', 'pulmonology'),
    ('heart', 'Heart', 'ecg_heart'),
    ('sleep', 'Sleep', 'bedtime'),
    ('mood', 'Mood', 'mood'),
    ('physical', 'Physical', 'fitness_center');

-- This creates a rule: Every text inside the 'category_ids' array 
-- MUST match a 'category_id' in the 'categories' table.
ALTER TABLE health_insights 
ADD CONSTRAINT fk_valid_category 
CHECK (
    NOT EXISTS (
        SELECT 1 
        FROM unnest(category_ids) AS cat_id 
        WHERE cat_id NOT IN (SELECT category_id FROM categories)
    )
);