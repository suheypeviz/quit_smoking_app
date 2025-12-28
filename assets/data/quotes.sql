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