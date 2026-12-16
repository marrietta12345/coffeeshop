# Requirements Document

## Introduction

### Purpose
This document specifies the requirements for improving the password reset functionality in the Kafelo coffee shop application. The current implementation requires users to enter their email address in the sign-in form before clicking "Forgot Password?", which creates confusion and poor user experience. This feature will introduce a dedicated forgot password screen with a clear, intuitive flow that guides users through the password reset process.

### Background
Currently, when users forget their password and attempt to reset it, they must:
1. Navigate to the sign-in page
2. Enter their email address in the email field
3. Click the "Forgot Password?" link
4. Receive a generic banner message

This flow is problematic because:
- Users who forgot their password are unlikely to also have their email readily available to type in a login form
- The error message "Enter your email above first, then tap this" is confusing and creates friction
- There is no dedicated interface explaining the password reset process
- Both customer and business owner sign-in pages have this same usability issue

### Scope
This feature will introduce a dedicated forgot password screen for both Coffee Explorer (customer) and Coffee Shop Owner account types. The new flow will provide a standalone page where users can enter their email, request a password reset link, receive clear feedback, and optionally resend the email if needed.

**In Scope:**
- New dedicated forgot password page UI
- Email input and validation on the forgot password page
- Password reset email sending via Firebase Auth
- Success confirmation screen after email is sent
- Resend functionality for users who didn't receive the email
- Navigation from both sign-in pages (customer and owner) to the forgot password page
- Error handling for invalid emails and network issues
- Support contact information display

**Out of Scope:**
- Actual password reset form (handled by Firebase email link)
- Email template customization (uses Firebase default templates)
- Alternative password reset methods (SMS, security questions)
- Account recovery for users who don't have access to their email

### Stakeholders
- **End Users (Coffee Explorers)**: Customers who need to reset their passwords
- **Business Users (Coffee Shop Owners)**: Shop owners who need to reset their passwords
- **Development Team**: Implementation and maintenance
- **UX/UI Team**: Design consistency with existing Kafelo design system

## Glossary

- **Coffee Explorer**: A customer user who browses and reviews coffee shops
- **Coffee Shop Owner**: A business user who manages their coffee shop's profile, menu, and reviews
- **Firebase Auth**: The authentication service used by Kafelo for user management
- **Password Reset Email**: An automated email sent by Firebase containing a secure link to reset the user's password
- **Sign-In Page**: The authentication screen where users enter credentials to access their account
- **Forgot Password Page**: The new dedicated screen where users request password reset emails
- **Email Confirmation Screen**: A screen shown after successfully sending a password reset email
- **Resend Function**: A feature allowing users to request another password reset email if the first was not received
- **Top Banner**: The existing UI component in Kafelo that displays temporary success or error messages at the top of the screen
- **Auth Text Field**: The existing reusable text input component used throughout Kafelo's authentication flows

## Requirements

### Requirement 1: Dedicated Forgot Password Page Navigation

**User Story:** As a user who has forgotten my password, I need to access a dedicated password reset screen from the sign-in page so that I can reset my password without confusion.

#### Acceptance Criteria

1.1 WHEN a Coffee Explorer user taps the "Forgot Password?" link on the customer sign-in page, THEN THE system SHALL navigate to the dedicated forgot password page

1.2 WHEN a Coffee Shop Owner user taps the "Forgot Password?" link on the business sign-in page, THEN THE system SHALL navigate to the dedicated forgot password page

1.3 WHEN the forgot password page is displayed, THEN THE system SHALL show a back button that returns to the previous sign-in page

1.4 WHEN the user navigates to the forgot password page, THEN THE system SHALL clear any email pre-filled from the sign-in form

### Requirement 2: Email Input and Validation

**User Story:** As a user on the forgot password page, I need to enter my email address and receive clear validation feedback so that I can ensure I'm requesting a reset for the correct account.

#### Acceptance Criteria

2.1 WHEN the forgot password page loads, THEN THE system SHALL display an email input field with the placeholder text "Enter your email address"

2.2 WHEN the user enters text in the email field, THEN THE system SHALL validate that the input contains the "@" symbol

2.3 WHEN the user submits an empty email field, THEN THE system SHALL display the error message "Please enter your email address"

2.4 WHEN the user submits an email without an "@" symbol, THEN THE system SHALL display the error message "Please enter a valid email address"

2.5 WHEN the user enters a valid email format, THEN THE system SHALL enable the "Send Reset Link" button

2.6 THE system SHALL use the existing AuthTextField component for consistency with other authentication pages

### Requirement 3: Password Reset Email Sending

**User Story:** As a user who has entered my email address, I need to request a password reset email so that I can regain access to my account.

#### Acceptance Criteria

3.1 WHEN the user taps the "Send Reset Link" button with a valid email, THEN THE system SHALL call Firebase Auth sendPasswordResetEmail with the provided email address

3.2 WHEN the password reset email is being sent, THEN THE system SHALL display a loading indicator on the button and disable user interaction

3.3 WHEN the password reset email is successfully sent, THEN THE system SHALL navigate to the email confirmation screen

3.4 IF Firebase Auth returns an error during email sending, THEN THE system SHALL display an appropriate error message using the existing signInErrorMessage utility

3.5 WHEN a network error occurs during email sending, THEN THE system SHALL display the error message "Network error. Please check your connection and try again."

3.6 THE system SHALL send password reset emails for both existing and non-existing email addresses (for security reasons to prevent email enumeration attacks)

### Requirement 4: Email Confirmation Screen

**User Story:** As a user who has requested a password reset, I need to see clear confirmation and next steps so that I know the email was sent and what to do next.

#### Acceptance Criteria

4.1 WHEN the password reset email is successfully sent, THEN THE system SHALL navigate to an email confirmation screen

4.2 WHEN the email confirmation screen is displayed, THEN THE system SHALL show the message "Password Reset Email Sent"

4.3 WHEN the email confirmation screen is displayed, THEN THE system SHALL show the user's email address that the reset link was sent to

4.4 WHEN the email confirmation screen is displayed, THEN THE system SHALL display instructional text "We've sent a password reset link to your email. Please check your inbox and follow the instructions."

4.5 WHEN the email confirmation screen is displayed, THEN THE system SHALL show a "Back to Sign In" button that navigates to the appropriate sign-in page (customer or owner)

4.6 WHEN the email confirmation screen is displayed, THEN THE system SHALL show a "Didn't receive email?" section with a "Resend" button

4.7 WHEN the email confirmation screen is displayed, THEN THE system SHALL include a note "Check your spam or junk folder if you don't see the email"

### Requirement 5: Resend Password Reset Email

**User Story:** As a user who didn't receive the password reset email, I need to request another email so that I can complete the password reset process.

#### Acceptance Criteria

5.1 WHEN the user taps the "Resend" button on the email confirmation screen, THEN THE system SHALL send another password reset email to the same email address

5.2 WHEN the resend is in progress, THEN THE system SHALL display a loading indicator and disable the "Resend" button

5.3 WHEN the resend is successful, THEN THE system SHALL display a success banner with the message "Reset email sent again. Please check your inbox."

5.4 WHEN the user taps "Resend" multiple times within 60 seconds, THEN THE system SHALL display a cooldown message "Please wait 60 seconds before requesting another email"

5.5 WHEN the resend encounters an error, THEN THE system SHALL display an appropriate error message using the top banner

### Requirement 6: Support and Help Information

**User Story:** As a user experiencing issues with password reset, I need access to support information so that I can get help if the automated process doesn't work.

#### Acceptance Criteria

6.1 WHEN the email confirmation screen is displayed, THEN THE system SHALL show a "Need more help?" section

6.2 WHEN the "Need more help?" section is displayed, THEN THE system SHALL include the text "If you continue to have issues, please contact support"

6.3 WHEN the email confirmation screen displays support information, THEN THE system SHALL provide a way to contact support (email link or in-app contact)

### Requirement 7: Visual Design and User Experience

**User Story:** As a user of the Kafelo application, I need the forgot password flow to match the existing design system so that the experience feels cohesive and professional.

#### Acceptance Criteria

7.1 THE forgot password page SHALL use the existing Kafelo color scheme defined in AppColors (darkBackground, primaryBrown, textDark, textGrey)

7.2 THE forgot password page SHALL use the same layout structure as other authentication pages (dark header, white content card with rounded top corners)

7.3 THE forgot password page SHALL use the existing AuthTextField component for the email input

7.4 THE forgot password page SHALL use a styled button matching the existing AuthSubmitButton component

7.5 THE email confirmation screen SHALL use appropriate spacing, typography, and iconography consistent with other Kafelo screens

7.6 WHEN form inputs are invalid, THEN THE system SHALL display inline error messages in red text below the input field

7.7 THE forgot password page title SHALL be "Reset Password" displayed in white text in the dark header section

### Requirement 8: Accessibility and Usability

**User Story:** As a user with accessibility needs, I need the forgot password flow to be accessible so that I can reset my password independently.

#### Acceptance Criteria

8.1 THE forgot password page SHALL provide text labels for all form inputs

8.2 THE forgot password page SHALL ensure all interactive elements (buttons, text fields) have sufficient touch target sizes (minimum 44x44 dp)

8.3 WHEN error messages are displayed, THEN THE system SHALL ensure they are clearly associated with their respective input fields

8.4 THE forgot password page SHALL support screen reader navigation with appropriate semantic labels

8.5 THE forgot password page SHALL ensure color is not the only means of conveying information (e.g., error states)

### Requirement 9: Account Type Differentiation

**User Story:** As either a Coffee Explorer or Coffee Shop Owner, I need the forgot password flow to work correctly for my account type so that I can reset my password and return to the appropriate section of the app.

#### Acceptance Criteria

9.1 WHEN a user accesses the forgot password page from the Coffee Explorer sign-in page, THEN THE system SHALL remember the account type context as "customer"

9.2 WHEN a user accesses the forgot password page from the Coffee Shop Owner sign-in page, THEN THE system SHALL remember the account type context as "owner"

9.3 WHEN the user taps "Back to Sign In" on the email confirmation screen after coming from the customer sign-in, THEN THE system SHALL navigate to the Coffee Explorer sign-in page

9.4 WHEN the user taps "Back to Sign In" on the email confirmation screen after coming from the owner sign-in, THEN THE system SHALL navigate to the Coffee Shop Owner sign-in page

9.5 WHEN the forgot password page displays instructional text, THEN THE system SHALL use appropriate terminology for the account type ("Coffee Explorer" or "Coffee Shop Owner")

### Requirement 10: Error Handling and Edge Cases

**User Story:** As a user experiencing technical issues during password reset, I need clear error messages and recovery options so that I can understand what went wrong and how to proceed.

#### Acceptance Criteria

10.1 WHEN Firebase Auth is unavailable or times out, THEN THE system SHALL display the error message "We're having trouble connecting. Please try again in a moment."

10.2 WHEN the user loses internet connectivity during the password reset process, THEN THE system SHALL display the error message "No internet connection. Please check your network and try again."

10.3 WHEN an unexpected error occurs, THEN THE system SHALL display the error message "Something went wrong. Please try again or contact support."

10.4 WHEN the user navigates away from the forgot password page and returns, THEN THE system SHALL clear any previously entered email address

10.5 WHEN errors occur, THEN THE system SHALL log error details for debugging purposes without exposing sensitive information to the user

10.6 THE system SHALL handle Firebase Auth rate limiting gracefully by displaying "Too many reset attempts. Please try again later."
