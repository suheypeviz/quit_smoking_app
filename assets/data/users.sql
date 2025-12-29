CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    user_name VARCHAR(100) NOT NULL,
    quit_date DATE
);

ALTER TABLE users ADD COLUMN password_hash VARCHAR(255);
ALTER TABLE users ADD COLUMN refresh_token_hash VARCHAR(255);
ALTER TABLE users ADD COLUMN token_revoked_at TIMESTAMP;