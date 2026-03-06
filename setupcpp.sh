#!/bin/bash

# Check for project name
if [ -z "$1" ]; then
    capcam_case_name="solution"
else
    capcam_case_name="$1"
fi

# Get current working directory
main_dir=$(pwd)

# Create folder structure
cd "$main_dir"
mkdir -p "$capcam_case_name"/{src,include,build}
cd "$capcam_case_name"/src

# Create main.cpp
cat <<EOF > main.cpp
#include <iostream>

using namespace std;

int main(int argc, char const *argv[]) 
{
    cout << "Hello, World!" << endl;
    return 0;
}
EOF

# Back to project root
cd ..

# Create CMakeLists.txt
cat <<EOF > CMakeLists.txt
# CMakeLists.txt
cmake_minimum_required(VERSION 3.10)
project($capcam_case_name)

# Set the C++ standard
set(CMAKE_CXX_STANDARD 20)

# Specify the source files
add_executable($capcam_case_name src/main.cpp)

# Add include directories
target_include_directories($capcam_case_name PRIVATE \${CMAKE_SOURCE_DIR}/include)

# Find and link any necessary packages using vcpkg
# Example: find_package(ZLIB REQUIRED)
# target_link_libraries($capcam_case_name PRIVATE ZLIB::ZLIB)
EOF

# Create Makefile
cat <<EOF > Makefile
# Makefile (sh-compatible; logs only, one-line summary)
CXX = g++
CXXFLAGS = -std=c++20 -Wall -Wextra -Iinclude

SRC = src/main.cpp
OBJ = \$(SRC:.cpp=.o)
EXE = src/main
TARGET = project1

# --- logging ---
LOG_DIR := log
RUN_ID  := \$(shell date +"%Y-%m-%d_%H-%M-%S")
RUN_LOG := \$(LOG_DIR)/build_\$(RUN_ID).log
REDIR   := >>\$(RUN_LOG) 2>&1

.PHONY: all prep summary clean
all: prep \$(TARGET) summary

prep:
	@mkdir -p \$(LOG_DIR)
	@echo "==== BUILD \$(RUN_ID) ====" > \$(RUN_LOG)
	@rm -f \$(LOG_DIR)/.failed

\$(TARGET): \$(OBJ)
	@echo "[LD ] \$(TARGET)" \$(REDIR)
	@\$(CXX) \$(CXXFLAGS) -o \$(TARGET) \$(OBJ) \$(REDIR) \\
	|| { echo "__BUILD_ERROR__ link \$(TARGET)" >> \$(RUN_LOG); rm -f \$(TARGET); touch \$(LOG_DIR)/.failed; true; }
	@echo "[LD ] \$(EXE)" \$(REDIR)
	@\$(CXX) \$(CXXFLAGS) \$(SRC) -o \$(EXE) \$(REDIR) \\
	|| { echo "__BUILD_ERROR__ link \$(EXE)" >> \$(RUN_LOG); rm -f \$(EXE); touch \$(LOG_DIR)/.failed; true; }

%.o: %.cpp
	@echo "[CXX] $<" \$(REDIR)
	@\$(CXX) \$(CXXFLAGS) -c $< -o \$@ \$(REDIR) \\
	|| { echo "__BUILD_ERROR__ compile \$<" >> \$(RUN_LOG); rm -f \$@; touch \$(LOG_DIR)/.failed; true; }

summary:
	@if [ -f \$(LOG_DIR)/.failed ]; then \\
		echo "Build failed. See \$(RUN_LOG)"; \\
	elif grep -qi 'warning:' \$(RUN_LOG); then \\
		echo "Build succeeded with warnings. See \$(RUN_LOG)"; \\
	else \
		echo "Build succeeded. See \$(RUN_LOG)"; \\
	fi

clean:
	@rm -f \$(OBJ) \$(TARGET) \$(EXE)
EOF

# Build using CMake
cd build
cmake .. -DCMAKE_TOOLCHAIN_FILE="/mnt/c/Program Files/vcpkg/scripts/buildsystems/vcpkg.cmake"
cmake --build .

# Go back to main folder
cd "$main_dir"

echo "Project '$capcam_case_name' created successfully in $main_dir/$capcam_case_name"
