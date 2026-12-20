CC      = gcc
CFLAGS  = -Wall -Wno-unused-function
TARGET  = pjp.exe

all: $(TARGET)

$(TARGET): lex.yy.c pjp.tab.c pjp.tab.h
	$(CC) $(CFLAGS) -o $(TARGET) pjp.tab.c lex.yy.c -lfl

pjp.tab.c pjp.tab.h: pjp.y
	bison -d pjp.y

lex.yy.c: pjp.l pjp.tab.h
	flex pjp.l

test: $(TARGET)
	bash run_my_tests.sh

clean:
	rm -f lex.yy.c pjp.tab.c pjp.tab.h $(TARGET)

.PHONY: all test clean
