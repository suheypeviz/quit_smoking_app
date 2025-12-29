# Refresh/Revoke Token Implementation Summary

## Overview
Database-backed refresh token management with token rotation and revocation has been successfully implemented.

## Database Changes

The following columns were added to the `users` table:
- `refresh_token_hash VARCHAR(255)` - Stores hashed refresh token for validation
- `token_revoked_at TIMESTAMP` - Tracks when tokens were revoked

## Implementation Details

### 1. Database Service Updates (`lib/data/database/database_service.dart`)

#### New Methods Added:

- **`storeRefreshTokenHash(int userId, String refreshTokenHash)`**
  - Stores the hashed refresh token in the database
  - Clears `token_revoked_at` when storing a new token (re-enables authentication)

- **`getRefreshTokenHash(int userId)`**
  - Retrieves the stored refresh token hash for a user

- **`isTokenRevoked(int userId)`**
  - Checks if tokens have been revoked for a user
  - Returns `true` if `token_revoked_at` is not null

- **`revokeTokens(int userId)`**
  - Revokes all tokens for a user by setting `token_revoked_at` to current timestamp
  - Clears the `refresh_token_hash` field

- **`validateRefreshToken(int userId, String refreshToken)`**
  - Validates a refresh token against the database
  - First checks if tokens are revoked
  - Then compares the provided token's hash with the stored hash

#### Table Schema Update:
The `createTable()` method now includes the new columns and handles migration for existing databases using `ALTER TABLE ... ADD COLUMN IF NOT EXISTS`.

### 2. User Repository Updates (`lib/data/repositories/user_repository.dart`)

#### Enhanced Methods:

- **`login()` and `register()`**
  - Now store refresh token hash in database after generating tokens
  - Tokens are stored both on device (secure storage) and in database (hash)

- **`refreshAccessToken()`**
  - Implements **refresh token rotation** for enhanced security
  - Validates refresh token against database before allowing refresh
  - Generates new access token AND new refresh token
  - Stores new refresh token hash in database
  - Old refresh token becomes invalid (rotation)

- **`validateAndRefreshTokens()`**
  - Checks if tokens are revoked in database before validation
  - Only refreshes if tokens are not revoked

- **`logout()`**
  - Now revokes tokens in database (sets `token_revoked_at`)
  - Clears tokens from device storage
  - Ensures tokens cannot be reused after logout

- **`revokeAllTokens()` (New)**
  - Additional method for security scenarios
  - Allows explicit token revocation without full logout flow

## Security Features

### 1. Token Rotation
- Every time a refresh token is used, a new refresh token is generated
- Old refresh token becomes invalid immediately
- Prevents token reuse attacks

### 2. Token Revocation
- Tokens can be revoked in the database
- Revoked tokens are rejected even if they haven't expired
- Useful for:
  - Logout
  - Security incidents
  - Password changes
  - Suspicious activity

### 3. Database Validation
- Refresh tokens are validated against database hash
- Prevents use of revoked or invalid tokens
- Ensures token integrity

## Token Flow

### Login/Register Flow
1. User authenticates with username/password
2. Access token (1 hour) and refresh token (7 days) are generated
3. Tokens stored on device (secure storage)
4. Refresh token hash stored in database
5. `token_revoked_at` is cleared (NULL)

### Token Refresh Flow
1. Access token expires
2. App requests refresh using refresh token
3. System validates refresh token:
   - Checks token structure (JWT validation)
   - Checks if tokens are revoked in database
   - Validates token hash against database
4. If valid:
   - New access token generated
   - **New refresh token generated (rotation)**
   - New refresh token hash stored in database
   - Old refresh token becomes invalid
5. If invalid:
   - Tokens cleared from device
   - User must login again

### Logout Flow
1. User initiates logout
2. `token_revoked_at` set to current timestamp in database
3. `refresh_token_hash` cleared from database
4. Tokens cleared from device storage
5. User session cleared
6. All tokens become invalid immediately

## Usage Examples

### Normal Token Refresh
```dart
// Automatically handled by AuthProvider
// When access token expires, refresh happens automatically
final isValid = await repository.validateAndRefreshTokens();
```

### Manual Token Revocation
```dart
// Revoke all tokens (e.g., for security incident)
await repository.revokeAllTokens();
```

### Logout with Revocation
```dart
// Logout automatically revokes tokens
await repository.logout();
// Tokens are now invalid in database
```

## Database Schema

```sql
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    user_name VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255),
    quit_date DATE,
    refresh_token_hash VARCHAR(255),  -- NEW
    token_revoked_at TIMESTAMP        -- NEW
);
```

## Security Considerations

1. **Token Hashing**: Refresh tokens are hashed using SHA-256 before storage (same as passwords)
2. **Token Rotation**: Prevents token reuse even if intercepted
3. **Immediate Revocation**: Tokens become invalid immediately upon revocation
4. **Database Validation**: All refresh operations validate against database
5. **No Token Storage**: Only hashes are stored, never the actual tokens

## Migration Notes

- Existing databases will automatically get the new columns via `ALTER TABLE`
- Existing users will have `NULL` values for new columns
- First login after migration will populate the refresh token hash
- No data migration needed

## Testing Checklist

- [x] Login stores refresh token hash in database
- [x] Register stores refresh token hash in database
- [x] Token refresh validates against database
- [x] Token refresh implements rotation (new refresh token generated)
- [x] Revoked tokens are rejected
- [x] Logout revokes tokens in database
- [x] Revoked tokens cannot be used for refresh
- [x] Token validation checks revocation status

