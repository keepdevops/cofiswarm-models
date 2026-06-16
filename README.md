# cofiswarm-models

Cofiswarm component: `models`.

- Layout: [REPO-STANDARD-LAYOUT](https://github.com/keepdevops/cofiswarmdev/blob/main/docs/REPO-STANDARD-LAYOUT.md)
- Migration: [MIGRATION-SPRINTS](https://github.com/keepdevops/cofiswarmdev/blob/main/docs/MIGRATION-SPRINTS.md)

## FHS paths

| Path | Purpose |
|------|---------|
| `/etc/cofiswarm/models/` | config |
| `/var/lib/cofiswarm/models/` | state |
| `/var/log/cofiswarm/models/` | logs |

## Test

```bash
./test/scripts/assert-layout.sh models
```
