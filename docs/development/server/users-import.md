# Users, setup and messages

## Users

- Creating a user sets no password: a setup token is created and the setup link is emailed in the user's language (the optional `language`, else the admin's request language). If the email fails the user still exists and the admin can resend later. Resending invalidates the previous token.
- Updating: null fields are unchanged. Deactivating a user also closes their realtime connections (the hub refuses inactive users on reconnect).
- Search: active users whose email or name contains the query; any authenticated user.
- Role names are parsed strictly ("Admin" or "User").

## Users file

Users travel to another instance as JSON without password hash, tokens, last login or internal ids; at the destination they get the setup email. Import has a `dryRun` step that only reports; otherwise new users are created without password (same rules as `CreateUserHandler`) with a setup token each, in one save, and emails are sent afterwards if `sendEmails` is on. Existing emails are never touched. The user report reasons are catalog texts. Limits are in `UserArchiveFormat`. Deactivated accounts get their email when the admin activates them and resends it. Export logs who exported and how many, never which users.

## Setup

The first Admin is created, with a password, while the instance has no users. It is anonymous by design; once a user exists it answers 409. Check and save must not interleave between two simultaneous first requests.

## Direct messages

A DM sends a secret message to the players of some characters: one message per character, addressed to its owner (404 if a character is not in the campaign, 400 if it has no player). Each recipient receives `MessageReceived`. DMs list what they sent, players what they received, newest first. Unread count is always 0 for DMs. Only the recipient may mark a message read (403 for other members, 404 for non-members).

## Releases

Admins publish a release with the APK in the same request (stored as an AppRelease file) or as the id of an already uploaded file. Checks run in order: metadata (400), repeated version or build (409), then the file (400/413). If saving fails the stored APK is removed. `GET /api/v1/app/latest` returns the latest release by build number (the app itself checks the GitHub releases); downloads are anonymous and named `opentrpg-{version}.apk`.
