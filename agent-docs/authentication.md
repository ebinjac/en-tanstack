# Authentication System Requirements

## Overview

The Ensemble Portal requires a complete authentication and authorization system that enables team-based access control. Users authenticate via AuthBlue SSO, register new teams for approval, and administrators manage team registration requests.

## Core Authentication Components

### 1. SSO Integration

**Provider**: AuthBlue SSO

**User Attributes Required**:
- First name
- Last name
- Full name
- ADS ID
- GUID
- Employee ID
- Email address
- Profile picture (optional)
- Group memberships (array of group names)

**Integration Modes**:
- **Development Mode**: Mock SSO user for local development without SSO infrastructure
- **Production Mode**: SSO integration via trusted Identity Provider (reverse proxy headers, signed JWT, or SSO callback)

**Security Requirement**: In non-development environments, client-supplied SSO payloads must be explicitly rejected to prevent forged identities.

### 2. Session Management

**Technology**: Encrypted cookie-based sessions

**Session Data Structure**:
- User information (firstName, lastName, email, adsId)
- Group memberships (array of group names)
- Team permissions (role and team associations)
- Session expiration timestamp
- Last refresh timestamp

**Cookie Configuration**:
- HTTP-only flag (prevents JavaScript access)
- Secure flag in production (HTTPS only)
- SameSite: Lax
- Max age: 7 days
- Path: Root (/)

**Session Lifecycle**:
- Created on successful SSO authentication
- Persisted across browser sessions
- Automatically refreshed permissions every 5 minutes
- Sliding window re-seal when 25% of session lifetime remains
- Destroyed on logout

### 3. Permission Resolution

**Mechanism**: User permissions are resolved by matching SSO groups against database team configurations.

**Resolution Logic**:
- Query all teams where user's SSO groups match either the team's userGroup or adminGroup
- If user matches both userGroup and adminGroup for a team, they receive ADMIN role (admin wins)
- If user matches only userGroup, they receive MEMBER role
- Permissions are cached in the session with a 5-minute TTL

**Permission Structure**:
- Role: ADMIN or MEMBER
- Team ID
- Team name

### 4. Authorization

**Middleware Architecture**:
- Base auth middleware: Attaches session to request context
- Require auth middleware: Enforces authentication, throws error if no session
- Authorization helpers: Assert team admin or team membership for specific operations

**Route Protection**:
- Authenticated routes: Redirect to landing page if no session
- Admin routes: Redirect to profile if user lacks admin role
- Team-specific routes: Verify team membership or admin status

### 5. Email Domain Guard

**Requirement**: Only `@aexp.com` email addresses are accepted during authentication.

### 6. Data Models

**Teams Table**:
- ID (UUID, primary key)
- Team name (unique, max 100 characters)
- User group (max 100 characters)
- Admin group (max 100 characters)
- Contact name (max 100 characters)
- Contact email (max 255 characters)
- Active status (boolean)
- Turnover grouping enabled (boolean)
- Created by, created at, updated by, updated at

**Team Registration Requests Table**:
- ID (UUID, primary key)
- Team name (max 100 characters)
- User group (max 100 characters)
- Admin group (max 100 characters)
- Contact name (max 100 characters)
- Contact email (max 255 characters)
- Status (pending, approved, rejected, processed)
- Requested by, requested at
- Reviewed by, reviewed at
- Comments (optional)
- Created at, updated at

### 7. Validation Requirements

**SSO User Validation**:
- All required attributes must be present
- Email must be valid format
- Groups must be an array

**Team Registration Validation**:
- Team name: 3-100 characters
- User group: 3-100 characters
- Admin group: 3-100 characters
- Contact name: 2-100 characters
- Contact email: Valid email format, max 255 characters
- Comments: Optional

**Request Status Update Validation**:
- Request ID: Valid UUID
- Status: Must be approved, rejected, or pending
- Comments: Optional

### 8. Security Considerations

**Input Validation**: All server-side inputs validated before processing.

**Session Security**: HTTP-only, secure (production), sameSite cookies with encryption.

**Authorization**: Middleware-based auth with route-level protection.

**Production SSO**: Client-supplied SSO payloads rejected; trusted IdP integration required.

**Email Domain Guard**: Only `@aexp.com` emails accepted.

### 9. Performance Considerations

**Database Indexes**: All frequently queried columns indexed (team name, contact email, status, requested at).

**Session Caching**: Permissions cached with 5-minute TTL.

**Query Key Factories**: Centralized query keys for efficient cache management.

**Targeted Invalidation**: Mutations invalidate only affected queries.

### 10. Error Handling Strategy

**Server Functions**: All errors caught and returned with user-friendly messages.

**Database Errors**: Logged without exposing internals to client.

**Email Failures**: Logged but do not fail parent operations.

**Client-Side**: Toast notifications for success/error feedback.

### 11. SSR/Hydration Safety

**Session Guard Component**: Handles loading/error states during session initialization.

**Hydration Boundaries**: Used to prevent hydration mismatches.

**Client-Only Data**: SSO hook data accessed only after mount.

## Authentication Flow

### Login Flow
1. User initiates login via AuthBlue SSO
2. SSO provides user attributes and group memberships
3. System validates SSO payload (rejected in production if client-supplied)
4. System verifies email domain (@aexp.com)
5. System resolves permissions from database by matching groups
6. System creates sealed session cookie
7. User is redirected to authenticated area

### Session Retrieval Flow
1. Application reads encrypted session cookie
2. System decrypts and verifies expiration
3. System checks if permissions need refresh (5-minute interval)
4. System returns session data or null

### Logout Flow
1. User initiates logout
2. System destroys session cookie
3. User is redirected to landing page

### Permission Refresh Flow
1. System detects stale permissions (older than 5 minutes)
2. System re-resolves permissions from database
3. System updates session with new permissions
4. System re-seals session cookie

## Team Registration Flow

### Registration Submission
1. Authenticated user submits team registration form
2. System validates all required fields
3. System checks team name availability (existing teams and pending requests)
4. System inserts registration request with status "pending"
5. System sends confirmation email to contact
6. User receives success notification

### Admin Review
1. Administrator views pending registration requests
2. Administrator filters/searches requests as needed
3. Administrator reviews detailed request information
4. Administrator approves or rejects request with optional comments
5. System updates request status
6. If approved: System creates new team record
7. System sends notification email to team contact
8. Administrator sees confirmation of action

## Access Control Matrix

| Page/Route | Access Level | Description |
|------------|--------------|-------------|
| Landing (/) | Public | Marketing page |
| Team Registration (/teams/register) | Authenticated | Multi-step team registration |
| Profile (/profile) | Authenticated | User profile with permissions |
| Admin Area (/admin) | Admin | Admin dashboard and management |
| Team Settings (/teams/:teamId/settings) | Team Admin | Team configuration |
| Team Tools (/teams/:teamId/*) | Team Member | Scorecard, turnover, link manager |