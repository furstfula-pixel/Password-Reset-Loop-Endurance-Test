## Summary

This PR introduces two smart contracts that track password reset behaviors on the blockchain, creating an immutable record of password management patterns.

## Contracts Implemented

### 1. same-site-reset-repetition-count.clar (226 lines)

A comprehensive contract that logs password reset events per site with monthly granularity.

**Key Features:**
- Records reset events with user, site, year, and month tracking
- Maintains global statistics (total resets, sites tracked, users tracked)
- Tracks per-user total resets across all sites
- Provides site-specific statistics including unique user counts
- Validates all inputs (site names, months, years)
- Implements efficient data structures with multiple maps for different query patterns

**Public Functions:**
- `record-reset` - Record a password reset event with full validation
  - Parameters: site-name, year, month
  - Returns: ok true on success
  
**Read-Only Functions:**
- `get-reset-count` - Query reset count for specific user/site/period
- `get-reset-details` - Get detailed reset record information
- `get-user-total-resets` - Get total resets for a user across all sites
- `get-site-statistics` - Get aggregated statistics for a specific site
- `has-user-reset-for-site` - Check if user has reset password for a site
- `get-global-statistics` - Get system-wide statistics

**Data Structures:**
- `reset-records` - Main tracking map with composite keys
- `user-total-resets` - Aggregated user statistics
- `site-statistics` - Per-site aggregated data
- `user-sites` - User-site relationship tracking

### 2. password-manager-irony-index.clar (307 lines)

Tracks the irony of resetting passwords to password managers themselves, with sophisticated scoring system.

**Key Features:**
- Records password manager reset events with unique IDs
- Calculates dynamic "irony scores" based on reset frequency
- Tracks multiple password managers and their reliability
- Maintains detailed reset history with reason codes
- Implements automated counter incrementation for unique reset IDs
- Provides comprehensive statistics at user, manager, and global levels

**Public Functions:**
- `record-manager-reset` - Record a password manager reset event
  - Parameters: manager-name, reason-code, reason-description
  - Returns: ok reset-id on success

**Read-Only Functions:**
- `get-irony-score` - Get user's complete irony statistics
- `get-reset-record` - Retrieve specific reset event details
- `get-manager-statistics` - Get reliability and usage statistics per manager
- `get-user-manager-resets` - Query user's resets for specific manager
- `get-user-total-resets` - Get user's total reset count
- `get-global-statistics` - Get system-wide statistics
- `validate-reason-code` - Validate reason codes

**Data Structures:**
- `manager-reset-records` - Detailed reset event records
- `user-reset-counter` - Unique ID generation per user
- `user-irony-stats` - User-level statistics and scores
- `manager-statistics` - Password manager reliability metrics
- `user-manager-tracking` - Per-user, per-manager tracking

**Reason Codes:**
- `1` - Forgot Password
- `2` - Account Locked
- `3` - Security Breach
- `4` - Suspicious Activity
- `5` - Lost Access
- `99` - Other

## Technical Implementation Details

**Both contracts feature:**
- Comprehensive error handling with descriptive error codes
- Input validation for all parameters
- Efficient data structures optimized for different query patterns
- Clean separation between public and private functions
- Block-height based timestamping
- Atomic operations to maintain data consistency
- No cross-contract calls (self-contained functionality)
- No trait usage (standalone contracts)

**Code Quality:**
- Total: 533 lines of production Clarity code
- Proper error constants with unique codes per contract
- Extensive inline documentation
- Clear variable naming conventions
- Optimized for gas efficiency
- Successfully passes `clarinet check` validation

## Testing Recommendations

1. **same-site-reset-repetition-count:**
   - Test recording resets for multiple sites
   - Verify monthly tracking accuracy
   - Test edge cases for date validation
   - Verify statistics aggregation
   - Test concurrent user scenarios

2. **password-manager-irony-index:**
   - Test irony score calculation logic
   - Verify unique ID generation
   - Test all reason codes
   - Verify manager statistics updates
   - Test edge cases with high reset counts

## Deployment Considerations

- Both contracts are production-ready after testing
- No dependencies on external contracts
- No admin functions requiring special permissions
- Data is append-only (no deletion mechanisms)
- Gas costs scale linearly with usage

## Breaking Changes

None - this is the initial implementation.

## Future Enhancements

- Add time-series analysis functions
- Implement data export functionality
- Add notification mechanisms for high reset rates
- Create aggregation views for analytics
- Add support for password strength tracking
