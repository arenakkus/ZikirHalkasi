# Media cost controls

Default production uploads disabled until security review.

Administrator settings: independent photo/video upload switches, photo max 300 KB, video max 15 seconds and 2 MB, 5 media uploads per account per day, emergency disable all uploads, separate download suspension, 24-hour status retention.

Enforce upload switches and byte limits server-side, not just in Flutter. Enforce duration and daily quotas through trusted backend validation and atomic counters. Reject unvalidated media before publication. Admin changes require verified administrator custom claims, audit logs and server validation. Clients cannot grant themselves admin access. Fail closed on missing configuration. Existing media remains subject to retention and deletion; disabling uploads alone does not stop download costs. Keep text and local counters available. Budget alerts are not hard spending caps. Add abuse prevention, reporting, moderation and child safety review before enabling media. Test emergency shutdown, concurrent quota enforcement and unauthorized configuration writes before deployment.
