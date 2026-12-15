CXX := g++
CXXFLAGS := -std=c++17 -Wall -Wextra -g -Ibuild

tablang: build/tablang.tab.c build/lex.yy.c
	$(CXX) $(CXXFLAGS) -o $@ $^

build/tablang.tab.c build/tablang.tab.h: src/tablang.y
	mkdir -p build
	bison -d -v -o build/tablang.tab.c $<

build/lex.yy.c: src/tablang.l build/tablang.tab.h
	flex -o $@ $<

clean:
	rm -rf build tablang

.PHONY: clean test

test: tablang
	tools/run-tests.sh
