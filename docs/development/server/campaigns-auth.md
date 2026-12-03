# Auth, campaigns, change requests and activity (Application layer)

- Auth: refresh tokens rotate; presenting an already revoked token is treated as theft and revokes every
  token of the user. Password reset never reveals whether the account exists (delivery failures are only
  logged). Setting a password consumes the link token and closes every open session of the user.
- Campaign not found is also returned to non-members so the campaign's existence is not revealed.
- Role changes: only DM and Player are assignable (`Owner` changes only by transfer). A player who still owns
  characters cannot become DM, and a member who owns characters cannot receive the ownership (409).
- Invitations: at least DM invites players, only the owner invites DMs; the invitee becomes a member on accept.
- Removing or leaving a campaign stops the user's open connections from receiving its events and tells the app.
- Deleting a campaign cascades its file rows; the bytes on disk are removed afterwards.
- Change requests: DMs see all of a campaign's requests, players only their own. Approval applies the payload
  in the same transaction with the same logic as a direct edit; removing an equipped item makes the system
  recalculate the sheet. `Other` requests carry nothing to apply (409). `Before` holds the previous values
  of what the payload changes (null when there is nothing to compare). `TypeLabel` is the localized name of
  `Type`: the core labels its own types, the campaign's system labels its types, any other type is shown as is.
- The activity feed is an in-memory ring buffer per campaign (200 entries), visible to DMs.
- Realtime notifications default to no-op; the API host replaces them with the SignalR notifier.
