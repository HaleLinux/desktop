# The compiled part of the desktop. It has to be built against exactly the Qt and KDE that it runs with, so it is built inside
# a copy of the system it belongs to: see colab/native.sh in the repository tooling.
PREFIX  ?= /usr
DESTDIR ?=
OUT     ?= build
JOBS    ?= $(shell nproc)

.PHONY: build check install clean

build:
	cmake -S . -B $(OUT) -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$(PREFIX) -DBUILD_TESTING=OFF --log-level=NOTICE
	cmake --build $(OUT) -j $(JOBS)

check:
	bash tests/check.sh $(OUT) $(JOBS)

install: build
	DESTDIR=$(DESTDIR) cmake --install $(OUT) --strip

clean:
	rm -rf $(OUT)
