CC = mpic++
CCFLAGS = -O2 -fopenmp
LDFLAGS = -L/usr/local/openblas/lib -lopenblas -lpthread -lm

CFLAGS = -I/usr/local/openblas/include

all: wordcount

wordcount: wordcount.cpp
	${CC} ${CCFLAGS} ${CFLAGS} wordcount.cpp -o wordcount ${LDFLAGS}

clean:
	rm -f wordcount

.PHONY: all clean
