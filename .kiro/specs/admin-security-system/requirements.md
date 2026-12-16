# Administrator Email and Security Approval System - Requirements

## 1. Overview

Implement a complete and secure Administrator Email and Security Approval system for the Kafelo coffee shop discovery application. This system will manage administrator authentication, authorization, security monitoring, and approval workflows for coffee shop branches.

## 2. User Roles

### 2.1 Administrator
- **Definition**: Authorized users with elevated privileges to manage the platform
- **Access**: Admin Dashboard, approval workflows, security monitoring, user management
- **Creation**: Only existing administrators can grant admin privileges (or initial system administrator)
- **Authentication**: Email/password with Firebase Authentication

### 2.2 Coffee Shop Owner
- **Definition**: Business users who manage coffee shop information
- **Access**: Owner dashboard, shop management, menu management
- **Restriction**: Can only manage branches associated with their approved account

### 2.3 Coffee Explorer (Customer)
- **Definition**: End users who discover and review coffee shops
- **Access**: Public map, reviews, favorites, collections
- **Restriction**: No administrative or management capabilities

## 3. Core Requirements

### 3.1 Administrator Authentication

#### 3.1.1 Administrator Login
- Administrators must log in with verified email addresses
- Use Firebase Authentication for secure credential management
- Separate admin login flow from customer/owner login
- Session-based authentication with configurable expiration
- Login monitoring and attempt tracking

#### 3.1.2 Email Verification
- All administrator emails must be verified before granting access
- Send verification email upon administrator account creation
- Block dashboard access until email is verified
- Provide option to resend verification email

#### 3.1.3 Administrator Privileges
- New accounts must NOT automatically receive admin privileges
- Only existing administrators can grant admin access to new users
- Initial system administrator must be created through secure backend process
- Users cannot self-assign administrator role through any interface

### 3.2 Password Recovery System

#### 3.2.1 Forgot Password Link
- Display "Forgot Password?" link on Sign In page
- Link redirects to dedicated Password Recovery page
- Must NOT require email input on Sign In page first

#### 3.2.2 Password Recovery Page
- Dedicated page with its own route (/password-recovery)
- Email address input field with validation
- "Send Reset Link" button
- Loading indicator during email send
- Clear navigation option to return to Sign In page
- Consistent design with existing Kafelo UI

#### 3.2.3 Reset Email Process
- Use Firebase Authentication sendPasswordResetEmail()
- Validate email address format before sending
- Display confirmation message after successful send
- Error handling for invalid/non-existent emails
- Allow user to request another reset email
- Clear instructions to check email and follow reset link

#### 3.2.4 Password Reset Flow
- Firebase-generated reset link in email
- Redirect to Firebase-hosted reset page (or custom if configured)
- User creates new secure password
- Redirect back to Sign In page after successful reset

### 3.3 Security Monitoring

#### 3.3.1 Login Monitoring
- Track all administrator login attempts (successful and failed)
- Record timestamp, IP address (if available), device information
- Store in Firestore `admin_login_logs` collection
- Display recent login activity on Admin Dashboard

#### 3.3.2 Session Management
- Configurable session expiration (default: 8 hours)
- Automatic logout after inactivity period
- Refresh token mechanism for active sessions
- Clear session data on logout

#### 3.3.3 Suspicious Activity Detection
- Track failed login attempts per email address
- Lock account after 5 consecutive failed attempts
- Send notification email for suspicious login patterns
- Display security alerts on Admin Dashboard

#### 3.3.4 Administrator Activity Audit Log
- Record all important administrator actions:
  - Login/logout events
  - Account changes (create, update, delete)
  - Branch approval/rejection decisions
  - Permission modifications
  - Security setting changes
- Store in Firestore `admin_audit_logs` collection
- Display in Admin Dashboard with filtering and search
- Include: timestamp, admin email, action type, affected resource, details

### 3.4 Administrator Approval and Security Dashboard

#### 3.4.1 Dashboard Layout
- Centralized security monitoring interface
- Tabs or sections for:
  - Administrator Accounts
  - Pending Branch Approvals
  - Security Alerts
  - Activity Audit Log
  - System Settings

#### 3.4.2 Administrator Account Management
- List all administrator accounts
- Display: email, verification status, last login, role, status
- Actions: Create new admin, suspend/reactivate, remove admin privileges
- Search and filter by email, status, role
- View individual admin activity history

#### 3.4.3 Branch Approval Workflow
- List all submitted coffee shop branches
- Display status: Pending, Approved, Rejected
- Review interface showing:
  - Branch name and address
  - Exact map coordinates (latitude/longitude)
  - Operating hours
  - Business information (permit, contact)
  - Supporting images (logo, gallery)
  - Owner information
- Approve or Reject with optional notes
- Approved branches become visible on public map
- Rejected branches remain hidden with notification to owner

#### 3.4.4 Security Alerts
- Display suspicious login attempts
- Show locked accounts
- Alert for unusual activity patterns
- Provide quick action buttons (unlock account, investigate, dismiss)

#### 3.4.5 Audit Log Viewer
- Searchable and filterable activity log
- Columns: Timestamp, Admin Email, Action Type, Resource, Details
- Export functionality (CSV or JSON)
- Date range filtering
- Pagination for large datasets

### 3.5 Coffee Shop Branch Approval

#### 3.5.1 Submission Process
- Owners submit branch information through Owner Dashboard
- Branch data stored in Firestore with `status: 'pending'`
- Owner receives confirmation of submission
- Branches remain hidden from public map until approved

#### 3.5.2 Administrator Review
- Administrators see pending branches in Admin Dashboard
- Review all submitted information and images
- Verify accuracy of location coordinates
- Check business information completeness
- Approve or reject with optional feedback

#### 3.5.3 Approval Actions
- **Approve**: Set `status: 'approved'`, branch appears on map, notify owner
- **Reject**: Set `status: 'rejected'`, add rejection reason, notify owner
- **Request Changes**: Set `status: 'changes_requested'`, send feedback to owner

#### 3.5.4 Owner Restrictions
- Owners can only view/edit branches associated with their account
- Cannot approve their own branches
- Cannot modify approval status
- Receive notifications for approval decisions

### 3.6 Backend Security

#### 3.6.1 Firebase Authentication
- Use Firebase Authentication for all user authentication
- Implement custom claims for administrator role
- Verify authentication tokens on all API calls

#### 3.6.2 Firestore Security Rules
- Restrict admin collections to users with admin custom claim
- Enforce owner can only access their own shop data
- Public read access only for approved branches
- No client-side privilege escalation possible

#### 3.6.3 Trusted Backend Operations
- Critical operations (grant admin, approve branch) through Cloud Functions
- Server-side validation of all permissions
- Audit logging on backend for critical operations

## 4. Data Models

### 4.1 Administrator User Document
```
users/{userId}
{
  email: string
  role: 'admin' | 'owner' | 'customer'
  emailVerified: boolean
  status: 'active' | 'suspended' | 'pending_verification'
  createdAt: timestamp
  createdBy: string (admin userId who created this admin)
  lastLogin: timestamp
  permissions: string[] (future: granular permissions)
}
```

### 4.2 Admin Login Log Document
```
admin_login_logs/{logId}
{
  adminId: string
  email: string
  timestamp: timestamp
  success: boolean
  ipAddress: string (optional)
  userAgent: string
  errorReason: string (if failed)
}
```

### 4.3 Admin Audit Log Document
```
admin_audit_logs/{logId}
{
  adminId: string
  email: string
  timestamp: timestamp
  actionType: string ('login', 'approve_branch', 'create_admin', etc.)
  resourceType: string ('branch', 'user', 'system')
  resourceId: string
  details: object
  ipAddress: string (optional)
}
```

### 4.4 Coffee Shop Branch Document (Updated)
```
shops/{shopId}
{
  ...existing fields...
  status: 'pending' | 'approved' | 'rejected' | 'changes_requested'
  submittedAt: timestamp
  reviewedAt: timestamp
  reviewedBy: string (admin userId)
  rejectionReason: string (if rejected)
  approvalNotes: string
}
```

## 5. User Flows

### 5.1 Password Recovery Flow
1. User clicks "Forgot Password?" on Sign In page
2. Navigate to Password Recovery page (/password-recovery)
3. User enters email address
4. Click "Send Reset Link"
5. System validates email and sends Firebase reset email
6. Display confirmation message
7. User checks email and clicks reset link
8. Firebase-hosted page allows password reset
9. User creates new password
10. Redirect to Sign In page

### 5.2 Administrator Login Flow
1. Administrator navigates to Admin Login page
2. Enter email and password
3. Submit login form
4. Firebase Authentication verifies credentials
5. Check if user has admin custom claim
6. Check email verification status
7. Log login attempt
8. Create secure session
9. Redirect to Admin Dashboard

### 5.3 Branch Approval Flow
1. Owner submits new branch information
2. Branch saved with status='pending'
3. Admin sees branch in Pending Approvals list
4. Admin clicks to review branch details
5. Admin reviews all information and images
6. Admin decides: Approve, Reject, or Request Changes
7. System updates branch status
8. Audit log records decision
9. Owner receives notification
10. If approved, branch appears on public map

### 5.4 Grant Admin Privileges Flow
1. Existing admin navigates to Administrator Management
2. Enter email of user to promote
3. System validates user exists and is not already admin
4. Admin confirms action
5. Backend Cloud Function sets admin custom claim
6. Audit log records privilege grant
7. New admin receives notification email
8. New admin can now access Admin Dashboard

## 6. Navigation Updates

### 6.1 New Routes
- `/admin-login` - Administrator login page
- `/password-recovery` - Password recovery page
- `/admin-dashboard` - Main admin dashboard
- `/admin/branches` - Branch approval management
- `/admin/users` - User and admin management
- `/admin/security` - Security monitoring
- `/admin/audit-log` - Activity audit log

### 6.2 Sign In Page Updates
- Add "Forgot Password?" link above or below sign-in button
- Link navigates to `/password-recovery`
- Maintain existing design consistency

## 7. Security Considerations

### 7.1 Authentication
- Never store passwords in Firestore (Firebase Authentication handles this)
- Use HTTPS for all authentication requests
- Implement CSRF protection if using custom backend
- Rate limit login attempts

### 7.2 Authorization
- Verify admin custom claim on every protected route
- Use Firestore Security Rules as primary authorization layer
- Double-check permissions on backend for critical operations
- Never trust client-side role checks alone

### 7.3 Data Protection
- Sensitive admin actions logged but not exposing PII unnecessarily
- IP addresses stored only if privacy policy allows
- Audit logs accessible only to administrators
- Implement data retention policy for logs

## 8. Acceptance Criteria

### 8.1 Password Recovery
- [ ] "Forgot Password?" link visible on Sign In page
- [ ] Link navigates to dedicated Password Recovery page
- [ ] Password Recovery page has email input and Send button
- [ ] Invalid email shows validation error
- [ ] Valid email sends Firebase reset email
- [ ] Confirmation message displayed after sending
- [ ] User can navigate back to Sign In page
- [ ] Reset email link works and allows password change
- [ ] Design matches existing Kafelo UI

### 8.2 Administrator Authentication
- [ ] Admin login separate from customer/owner login
- [ ] Email verification required before dashboard access
- [ ] Only users with admin custom claim can access dashboard
- [ ] Sessions expire after configured period
- [ ] Login attempts logged to Firestore

### 8.3 Administrator Management
- [ ] Only existing admins can create new admin accounts
- [ ] New admin accounts require email verification
- [ ] Admin list shows all administrators with status
- [ ] Admins can be suspended/reactivated
- [ ] Cannot self-assign admin privileges

### 8.4 Branch Approval
- [ ] All new branches start with 'pending' status
- [ ] Pending branches not visible on public map
- [ ] Admin dashboard shows all pending branches
- [ ] Admin can review complete branch information
- [ ] Admin can approve or reject with notes
- [ ] Approved branches appear on map
- [ ] Owner receives notification of decision
- [ ] Owners can only manage their own branches

### 8.5 Security Monitoring
- [ ] Login attempts tracked and displayed
- [ ] Failed login attempts trigger account lock after 5 attempts
- [ ] Suspicious activity alerts shown on dashboard
- [ ] All admin actions logged to audit log
- [ ] Audit log searchable and filterable

### 8.6 Firestore Security Rules
- [ ] Only admins can read/write admin collections
- [ ] Owners can only access their own shops
- [ ] Public can only read approved branches
- [ ] No client-side privilege escalation possible

## 9. Technical Implementation Notes

- Use Firebase Authentication custom claims for admin role
- Create Cloud Functions for privilege-granting operations
- Implement Firestore Security Rules for data access control
- Use Flutter state management (Provider or Riverpod) for admin state
- Maintain consistent theme with existing Kafelo design
- Ensure mobile-responsive design for all admin pages

## 10. Future Enhancements (Out of Scope)

- Multi-factor authentication (2FA)
- Granular permission system (role-based access control)
- Advanced analytics and reporting
- Automated branch verification using Google Places API
- Batch approval/rejection operations
- Admin notification preferences
