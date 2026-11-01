# Sorted Out status

The Sorted Out app reads `notice.json` from here whenever its own server
(`api.lifeledzer.com`) is not answering, so people hear about an outage even
though the website, which normally carries notices, is down with it.

**Nothing to do day to day.** `watch.sh` runs every five minutes
(`.github/workflows/watch.yml`):

- Server down on two checks a minute apart: it posts an outage notice here,
  and that run fails, so GitHub emails you. Once per outage.
- Server back: it removes the notice.

**To tell people more** (an expected time, say) during an outage, edit
`notice.json` on github.com. Give it a new `id` so the app shows it again, and
remove `"auto": true` so it stays until you delete it. The app shows a notice
from here only while it cannot reach the server, so a leftover one never shows
once things are back.

```json
{
  "id": "2026-11-01-db",
  "level": "warning",
  "title": "Groups are down for now",
  "message": "We're moving to a bigger server. Groups will be back by 11 pm IST. Your spends are safe on your phone.",
  "until": "2026-11-02T00:00:00Z"
}
```

Planned downtime is announced on the server itself, before it starts, with
`deploy/notice.sh` in the backend repository.
