CXXFLAGS ?= -std=c++17 -Wall -Wextra

TARGET := test
SOURCES := src/test.cpp $(wildcard src/sgp4/*.cpp)

.PHONY: all clean

all: $(TARGET)

$(TARGET): $(SOURCES)
	g++ $(CXXFLAGS) -o $@ $(SOURCES)

clean:
	$(RM) $(TARGET) $(TARGET).exe
