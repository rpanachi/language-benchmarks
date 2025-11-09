CC=gcc
CFLAGS=-Wall -O2
LDFLAGS=-lm

# Download cJSON if not present
CJSON_DIR=cjson
CJSON_URL=https://github.com/DaveGamble/cJSON/archive/refs/heads/master.zip

all: for_loop foreach map_reduce

cjson/cJSON.c:
	@echo "Downloading cJSON..."
	@mkdir -p cjson
	@curl -L -o cjson.zip $(CJSON_URL) 2>/dev/null || wget -O cjson.zip $(CJSON_URL) 2>/dev/null || echo "Please download cJSON manually from https://github.com/DaveGamble/cJSON"
	@unzip -q cjson.zip -d cjson_temp 2>/dev/null || true
	@cp cjson_temp/cJSON-master/cJSON.c cjson/ 2>/dev/null || cp cjson_temp/cJSON-*/cJSON.c cjson/ 2>/dev/null || true
	@cp cjson_temp/cJSON-master/cJSON.h cjson/ 2>/dev/null || cp cjson_temp/cJSON-*/cJSON.h cjson/ 2>/dev/null || true
	@rm -rf cjson_temp cjson.zip 2>/dev/null || true

for_loop: for_loop.c utils.c cjson/cJSON.c
	$(CC) $(CFLAGS) -o for_loop for_loop.c utils.c cjson/cJSON.c $(LDFLAGS)

foreach: foreach.c utils.c cjson/cJSON.c
	$(CC) $(CFLAGS) -o foreach foreach.c utils.c cjson/cJSON.c $(LDFLAGS)

map_reduce: map_reduce.c utils.c cjson/cJSON.c
	$(CC) $(CFLAGS) -o map_reduce map_reduce.c utils.c cjson/cJSON.c $(LDFLAGS)

clean:
	rm -f for_loop foreach map_reduce
	rm -rf cjson

.PHONY: all clean

