---
"posthog_flutter": patch
---

The debug log for a `beforeSend` callback that throws now names the dropped event and the exception's type instead of printing the exception's message, which could hold the data the callback was removing
