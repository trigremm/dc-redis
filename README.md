# dc-redis

Redis 7 with RDB persistence.

> **Note:** Using Redis 7 for compatibility with existing deployments. Latest available: 8.6-alpine.

## Quick start

```bash
cp .env.sample .env
vim .env
make up
```

## Commands

### Lifecycle

```
make d          # deploy (git pull + recreate)
make r          # recreate (build + stop + up)
make up         # start
make stop       # stop
make down       # stop and remove
make ps         # status
make l          # follow logs
```

### Redis

All commands run inside Docker — no host dependencies required.

```
make redis-shell      # connect to redis-cli
make redis-info       # show redis server info
make redis-backup     # BGSAVE + copy dump.rdb to .docker_volumes/backups/
make test             # run smoke tests (ping, set/get, bgsave)
```

## Backups

RDB snapshots are copied to `.docker_volumes/backups/dump_<timestamp>.rdb`.
