# LegoMarvelAvengersTweaks: build with the x86_64 MinGW-w64 toolchain (Arch/CachyOS: pacman -S mingw-w64-gcc)
CC      = x86_64-w64-mingw32-gcc
CFLAGS  = -O2 -Wall -Wextra
LDFLAGS = -shared -s -static-libgcc
VERSION = 0.1

all: LegoMarvelAvengersTweaks.asi

LegoMarvelAvengersTweaks.asi: src/legomarvelavengerstweaks.c
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $<

dist: LegoMarvelAvengersTweaks.asi
	@mkdir -p dist
	python3 -c "import zipfile; z=zipfile.ZipFile('dist/LegoMarvelAvengersTweaks-$(VERSION).zip','w',zipfile.ZIP_DEFLATED); [z.write(f) for f in ('LegoMarvelAvengersTweaks.asi','LegoMarvelAvengersTweaks.ini','README.md','README.es.md','LICENSE')]; z.close()"

clean:
	rm -rf LegoMarvelAvengersTweaks.asi dist

.PHONY: all dist clean
