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