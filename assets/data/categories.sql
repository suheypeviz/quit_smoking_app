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