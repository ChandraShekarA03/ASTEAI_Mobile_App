# ASTEAI Requirements Tracker

Legend: [x] done, [~] in progress, [ ] not started

## 1. Overall Product Logic
- [x] Public marketing/onboarding layer exists
- [x] Buyer workspace exists
- [x] Expert workspace exists
- [x] Admin control center exists
- [x] Progression gating implemented at app level
- [x] Full marketplace workflow objects and backend persistence

## 2. Entry and First-Time Experience
- [x] Anonymous users land on public content
- [x] Authenticated users redirect into role-specific workspace
- [x] Admin route exists
- [x] Returning user preferences are persisted locally
- [x] Remember last logged-out page before login
- [x] Continue where you left off prompt
- [x] Fully restore preferred dashboard/route from backend

## 3. Authentication and Account Logic
- [x] Auth session is wired to Supabase config
- [x] Role-based login flow exists in demo mode
- [x] Account blocked state page exists
- [x] Real email/password sign in with Supabase
- [x] Signup with role selection
- [x] Forgot password / reset password
- [x] Email OTP verification
- [x] 2FA verification
- [x] External auth callbacks
- [x] Account deletion/deactivation flows
- [x] Real logout via Supabase session
- [x] Hydrate profile after login from Supabase
- [x] Language sync on login and reset on logout

## 4. Role Logic
- [x] Buyer role exists
- [x] Expert role exists
- [x] Admin role exists
- [x] Role-based route guarding exists
- [x] Role-based navigation exists
- [x] Role-switching concept planned in architecture
- [x] Backend-driven role switching support

## 5. Profile Completion and Access Gates
- [x] Progression gating model exists in app state
- [x] Expert verification gate exists
- [x] Suspended/banned/deleted gate exists
- [x] Buyer approval gate for messaging/collaboration
- [x] Completion nudges and referral holds
- [x] Backend-driven completion requirements

## 6. Public Marketing and Information Layer
- [x] Landing page exists
- [x] Pricing page
- [x] How it works page
- [x] About page
- [x] Contact page
- [x] Careers page
- [x] Blog page
- [x] Legal/policy pages

## 7. Buyer Workspace Logic
- [x] Buyer workspace shell exists
- [x] Buyer dashboard tabs exist
- [x] Buyer-facing permission rules exist
- [x] Projects list screen backed by Supabase
- [x] Proposals list screen backed by Supabase
- [x] Hiring flow
- [x] Contract creation and activation flow
- [x] Milestones/revisions/payments flow
- [x] Buyer messages screen backed by Supabase
- [x] Buyer wallet screen backed by Supabase
- [x] Translation for buyer project/contract text

## 8. Expert Workspace Logic
- [x] Expert workspace shell exists
- [x] Expert dashboard tabs exist
- [x] Verification-gated expert permissions exist
- [x] Profile completion screen
- [x] Project discovery screen backed by Supabase
- [x] Proposal submission flow
- [x] Services management screen
- [x] Products management screen
- [x] Contract acceptance/delivery flow
- [x] Earnings screen backed by Supabase
- [x] Reputation/rank UI backed by Supabase

## 9. Marketplace Discovery Logic
- [x] Experts discovery screen
- [x] Projects discovery screen
- [x] Services discovery screen
- [x] Products discovery screen
- [x] Search/filter/sort backend queries
- [x] AI-assisted matching
- [x] Credit-gated AI refresh/recommendation flows
- [x] Recommendation caching

## 10. Projects Logic
- [x] Project model
- [x] Project lifecycle states
- [x] Buyer create/edit project flow
- [x] Open/active/paused/cancelled/completed filtering
- [x] Role-aware project visibility

## 11. Proposals Logic
- [x] Proposal model
- [x] Proposal list by buyer and expert
- [x] Proposal status tracking
- [x] Proposal-to-contract conversion

## 12. Contracts Logic
- [x] Contract model
- [x] NDA/signing steps
- [x] Escrow funding
- [x] Activation conditions
- [x] Revision flow
- [x] Dispute flow
- [x] Completion/review flow

## 13. Orders Logic
- [x] Buyer order model
- [x] Expert gig order model
- [x] Order detail pages
- [x] Service and product order flow

## 14. Services Logic
- [x] Service model
- [x] Service create/edit/manage flow
- [x] Service marketplace detail screen

## 15. Products Logic
- [x] Product model
- [x] Product create/edit/manage flow
- [x] Product marketplace detail screen
- [x] Buyer purchase/download flow

## 16. Messaging Logic
- [x] Realtime chat
- [x] Typing indicators
- [x] Attachments
- [x] Voice messages
- [x] Message moderation
- [x] Translation support
- [x] Report abuse flow
- [x] Unread counts/notifications

## 17. Support and Help Desk Logic
- [x] Support widget
- [x] Help desk ticket submission
- [x] Support categories
- [x] Attachments for support
- [x] AI-assisted support matching
- [x] Chat-based support intake

## 18. Admin Logic
- [x] Admin workspace shell exists
- [x] Admin route guarding exists
- [x] User review queue
- [x] Expert verification queue
- [x] Project moderation queue
- [x] Contract oversight
- [x] Dispute resolution tools
- [x] Report handling
- [x] Financial visibility screens
- [x] Analytics screens
- [x] Circumvention monitoring
- [x] Credits/settings management
- [x] Zero-result outreach suggestions

## 19. Verification and Trust Logic
- [x] Verification state exists in session model
- [x] Blocked states exist
- [x] Expert verification workflow
- [x] Buyer approval workflow
- [x] Scoring/rank/tier system
- [x] Review system
- [x] AI interview/assessment flow
- [x] Referral and reputation signals

## 20. Wallet, Credits, and Payments Logic
- [x] Wallet concept appears in buyer/expert/admin shells
- [x] Credits model
- [x] Earnings/spending screens
- [x] Invoices
- [x] Escrow funding/release
- [x] Payment flow inside contracts

## 21. Localization and Currency Logic
- [x] Language and currency are stored in session
- [x] Language switcher UI
- [x] Currency switcher UI
- [x] Translation of dynamic marketplace text
- [x] Localized formatting across dashboards

## 22. Notifications and Activity Logic
- [x] Notification center
- [x] Badge counts
- [x] Pending action prompts
- [x] Activity feed

## 23. Onboarding and Tour Logic
- [x] Guided onboarding tour
- [x] Step-by-step role-specific hints
- [x] Completion nudges

## 24. Check-In and Engagement Logic
- [x] Daily check-in flow
- [x] Availability/status signaling
- [x] Engagement loop UI

## 25. AI-Assisted Logic
- [x] AI matching for experts/projects
- [x] AI support search
- [x] AI-assisted chat
- [x] Recommendation refresh powered by AI
- [x] Credit-based AI usage rules

## 26. Moderation and Safety Logic
- [x] Content filtering
- [x] Message moderation
- [x] Reporting flows
- [x] Admin safety indicators

## 27. Analytics and Tracking Logic
- [x] Page view tracking
- [x] Funnel tracking
- [x] Role-aware analytics
- [x] Search/support usage tracking

## 28. Offline and Session Resilience Logic
- [x] Better route restoration on reload
- [x] Offline/caching strategy
- [x] Safe DOM/interaction guards

## 29. Visual/Interaction Logic
- [x] Floating/global app controls present in shell
- [x] Dense workflow navigation structure exists
- [x] Support widgets
- [x] Drawer/sheet patterns for heavy workflows

## 30. Major User Journeys End to End
- [x] Buyer journey fully implemented
- [x] Expert journey fully implemented
- [x] Admin journey fully implemented

## 31. Current Build Status
- [x] Flutter app scaffolded
- [x] Flutter SDK installed locally
- [x] Android platform folder created
- [x] iOS platform folder created
- [x] Supabase URL and anon key configured for app use
- [x] Session state model created
- [x] Role-based route guarding created
- [x] Blocked account and verification fallback pages created
- [x] Shared workspace shell created
- [x] Permission model created
- [x] Supabase auth/profile hydration started
- [x] End-to-end auth flow from Supabase
- [x] Email OTP and TOTP MFA flows
- [x] OAuth callback route
- [x] Mobile deep-link callback configuration
- [x] Continue where you left off flow
- [x] Analyzer clean (zero issues, const constructors optimized)
- [x] Buyer proposals list backed by Supabase
- [x] Buyer messages list backed by Supabase
- [x] Buyer wallet balance and transactions backed by Supabase
- [x] Expert opportunities discovery screen backed by Supabase
- [x] Expert proposal submission flow (manual form + Supabase insert)
- [x] Expert services management screen backed by Supabase
- [x] Expert earnings profile screen backed by Supabase
- [x] Real backend data screens in progress
- [x] Production polish and testing
