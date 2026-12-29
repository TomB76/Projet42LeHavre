#!/bin/bash
rm -r "checker_linux"
rm -r "PswapTester/"
make fclean >/dev/null 2>&1 || true
rm -r "$0"
