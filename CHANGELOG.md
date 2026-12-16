# Kafelo - Changelog

## [Latest Updates] - December 17, 2026

### Password Recovery System - Fixed ✅

#### Issue
- Duplicate "Forgot Password?" links appeared on sign-in pages
- One link required email input on sign-in page first (showed error message)
- Confusing user experience

#### Solution (Commit: 2e95c96)
- Removed duplicate "Forgot Password?" link
- Kept single link beside "Remember me" checkbox
- Link navigates to dedicated Password Recovery page (`/password-recovery`)
- Password Recovery page has its own email input field
- No longer requires email on sign-in page before accessing password recovery
- Applied to both customer and business owner sign-in pages

#### Features
- ✅ Independent password recovery page
- ✅ Email validation and error handling
- ✅ Firebase password reset integration
- ✅ Success confirmation messages
- ✅ Resend email option
- ✅ Back to sign-in navigation

---

## Administrator Email and Security Approval System

### Owner Account Approval (Commit: 1381472)
- Admin can approve/reject owner account registrations
- Owner accounts set to `pending_approval` status on signup
- Pending approval page shown to owners after registration
- Status checks on owner sign-in (blocks pending/rejected accounts)
- Audit logging for approval/rejection actions

### Coffee Shop Branch Approval (Commit: d743acf)
- Admin can approve/reject coffee shop submissions
- Shop status field: pending/approved/rejected
- Filter by status in admin dashboard
- Rejection reasons support
- Audit trail for all actions

### Admin Dashboard (Commit: d29fba5)
- 5-tab navigation: Overview, Branches, Owners, Users, Audit Log
- Login attempt tracking
- Email verification requirement for admins
- Security monitoring

### Admin Authentication (Commit: 369b2f8)
- Admin role and authentication service
- Login logs collection
- Audit logs collection
- Role-based access control

### Password Recovery (Commit: 615789e)
- Dedicated password recovery page
- Firebase password reset email
- Success/error message handling
- Note: Initial implementation had duplicate links (fixed in 2e95c96)

---

## Firebase Collections

### New Collections Added
- `admin_login_logs` - Admin login attempt tracking
- `admin_audit_logs` - Admin action logging (approvals, rejections)

### Updated Collections
- `users` - Added fields: `status`, `approvedAt`, `approvedBy`, `rejectedAt`, `rejectedBy`, `rejectionReason`
- `shops` - Added fields: `status`, `submittedAt`, `reviewedAt`, `reviewedBy`, `rejectionReason`

---

## Routes Added

- `/password-recovery` - Password recovery page
- `/admin-login` - Admin login page
- `/admin-dashboard` - Admin dashboard (5 tabs)
- `/owner-pending` - Owner pending approval page

---

## Testing Checklist

### Password Recovery
- [x] Click "Forgot Password?" on sign-in page
- [x] Navigate to Password Recovery page
- [x] Enter email (without entering on sign-in page first)
- [x] Send reset link
- [x] Receive Firebase password reset email
- [x] See success/error messages

### Owner Account Approval
- [x] Owner signs up → redirected to pending approval page
- [x] Owner cannot access dashboard (status = pending)
- [x] Admin approves owner account
- [x] Owner can now sign in and access dashboard

### Branch Approval
- [x] Owner submits coffee shop
- [x] Shop status = pending
- [x] Admin views pending shop in Branches tab
- [x] Admin approves/rejects shop
- [x] Approved shops appear on customer map

### Admin Dashboard
- [x] Create admin account (role = 'admin')
- [x] Sign in at `/admin-login`
- [x] Access 5 tabs
- [x] View login attempts
- [x] View audit logs

---

## Known Issues

None currently.

---

## Future Enhancements

- Email notifications for owner approvals/rejections
- Admin user management (create/edit/delete admins)
- Bulk approve/reject functionality
- Advanced filtering and search in admin dashboard
- Export audit logs to CSV
- Owner appeal process for rejected accounts

---

## Contributors

- Kiro AI Assistant
- Kafelo Development Team

---

## Repository

**GitHub**: https://github.com/marrietta12345/coffeeshop.git  
**Branch**: main  
**Latest Commit**: 2e95c96
