CC = gcc
CFLAGS = -Wall -Wextra
LEX = flex

all: parser1 parser2

parser1: parser1.l
	$(LEX) -o parser1.yy.c parser1.l
	$(CC) $(CFLAGS) -o parser1 parser1.yy.c
	rm -f parser1.yy.c

parser2: parser2.c
	$(CC) $(CFLAGS) -o parser2 parser2.c

clean:
	rm -f parser1 parser2 parser1.yy.c

.PHONY: all clean
