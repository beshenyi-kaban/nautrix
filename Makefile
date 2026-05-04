.PHONY: all build test clean

all: build

build:
	gprbuild -P nautrix.gpr

test: build
	./bin/test_kalman
	./bin/test_fusion
	./bin/test_association

clean:
	gprclean -P nautrix.gpr
	rm -rf obj bin
