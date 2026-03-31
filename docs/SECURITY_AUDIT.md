# Security Audit

## Critical finding fixed
1. `android/app/google-services.json` was present in the uploaded source with a real-looking API key value.
   - Risk: accidental secret exposure in repository history and copied builds.
   - Action taken: replaced with placeholder values and added `.gitignore` protection.

## Remaining must-fix items before production release
1. Move all production Firebase config handling to proper environment-managed release flow.
2. Verify no frontend code directly embeds Gemini, Resend, Supabase service-role, or Sentry auth secrets.
3. Ensure backend verifies Firebase ID tokens server-side for every protected API.
4. Add rate limiting, request validation, and audit logging on all AI and materials endpoints.
5. Rotate any Firebase or Google API credentials that were previously committed.

## Release status
- Security posture improved.
- Production release should stay blocked until credential rotation and backend verification are complete.
