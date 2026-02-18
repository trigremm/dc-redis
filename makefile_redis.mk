# makefile_redis.mk
# Redis commands (all run inside Docker, no host dependencies)

.PHONY: redis-shell redis-info redis-backup test

redis-shell:
	$(DC_BIN) exec redis redis-cli

redis-info:
	$(DC_BIN) exec redis redis-cli info

redis-backup:
	$(DC_BIN) exec redis redis-cli BGSAVE
	@sleep 1
	@mkdir -p .docker_volumes/backups
	@cp .docker_volumes/redis/dump.rdb .docker_volumes/backups/dump_$$(date +%Y%m%d_%H%M%S).rdb
	@echo "Backup files:"
	@ls -1t .docker_volumes/backups/ | head -3

test:
	@echo "Starting redis..."
	$(DC_BIN) up -d
	@echo "Waiting for healthcheck..."
	@for i in 1 2 3 4 5; do \
		$(DC_BIN) exec redis redis-cli ping | grep -q PONG && break || sleep 2; \
	done
	@echo "Test PING..."
	$(DC_BIN) exec redis redis-cli ping | grep -q PONG && echo "PASS: PING" || (echo "FAIL: PING" && exit 1)
	@echo "Test SET/GET..."
	$(DC_BIN) exec redis redis-cli SET test_key test_value | grep -q OK && echo "PASS: SET" || (echo "FAIL: SET" && exit 1)
	$(DC_BIN) exec redis redis-cli GET test_key | grep -q test_value && echo "PASS: GET" || (echo "FAIL: GET" && exit 1)
	$(DC_BIN) exec redis redis-cli DEL test_key > /dev/null
	@echo "Test BGSAVE..."
	$(DC_BIN) exec redis redis-cli BGSAVE | grep -q "Background saving" && echo "PASS: BGSAVE" || (echo "FAIL: BGSAVE" && exit 1)
	@echo ""
	@echo "All tests passed!"
