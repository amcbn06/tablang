CXX := g++
CXXFLAGS := -std=c++17 -Wall -Wextra -g -Ibuild

tablang: build/tablang.tab.c build/lex.yy.c
	$(CXX) $(CXXFLAGS) -o $@ $^

build/tablang.tab.c build/tablang.tab.h: src/tablang.y
	mkdir -p build
	bison -d -v -Wcounterexamples -Werror=conflicts-sr -Werror=conflicts-rr -o build/tablang.tab.c $<

build/lex.yy.c: src/tablang.l build/tablang.tab.h
	flex -o $@ $<

clean:
	rm -rf build tablang

check: check-comments test

check-comments:
	tools/check-comments.sh

hooks:
	ln -sf ../../tools/pre-push .git/hooks/pre-push

.PHONY: clean test check check-comments hooks

test: tablang
	tools/run-tests.sh
