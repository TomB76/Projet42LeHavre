.PHONY: all clean build test

# Colors
RED = \033[0;31m
GREEN = \033[0;32m
YELLOW = \033[1;33m
BLUE = \033[0;34m
NC = \033[0m

all: build test

build:
	@$(MAKE) -C .. all

clean:
	@$(MAKE) -C .. clean

fclean: clean
	@$(MAKE) -C .. fclean

re: fclean build

test: build
	@bash ./test.sh
