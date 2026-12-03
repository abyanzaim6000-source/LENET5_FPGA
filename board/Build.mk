CXX ?= g++
CXXFLAGS ?= -O3

liblenet5_native.so: native.cpp
	$(CXX) $(CXXFLAGS) -std=c++17 -Wall -Wextra -pedantic -fPIC -shared $< -o $@
