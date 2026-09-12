CC      := gcc
CFLAGS  := -std=c99 -pedantic -Wall -Wextra -Werror -g

SRC_DIR := src
INC_DIR := include
OBJ_DIR := build
TARGET  := ${OBJ_DIR}/acc

SRCS    := $(wildcard $(SRC_DIR)/*.c)
OBJS    := $(patsubst $(SRC_DIR)/%.c, $(OBJ_DIR)/%.o, $(SRCS))
DEPS    := $(OBJS:.o=.d)

CPPFLAGS := -I$(INC_DIR) -MMD -MP
-include $(DEPS)



.PHONY: clean compdb all

clean:
	@rm -rf $(OBJ_DIR) $(TARGET) .cache

all: compdb $(TARGET)

$(TARGET): $(OBJS)
	@$(CC) $(LDFLAGS) -o $@ $^

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | $(OBJ_DIR)
	@$(CC) $(CPPFLAGS) $(CFLAGS) -c -o $@ $<

$(OBJ_DIR):
	@mkdir -p $(OBJ_DIR)

compdb:
	@printf '[\n' > compile_commands.json
	@first=1; \
	for src in $(SRCS); do \
		[ $$first -eq 1 ] && first=0 || printf ',\n' >> compile_commands.json; \
		printf '  {\n    "directory": "%s",\n    "command": "%s %s %s -c %s",\n    "file": "%s"\n  }' \
			"$(CURDIR)" "$(CC)" "$(CPPFLAGS)" "$(CFLAGS)" "$$src" "$$src" >> compile_commands.json; \
	done
	@printf '\n]\n' >> compile_commands.json

