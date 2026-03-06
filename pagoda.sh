#!/bin/bash

# Check the command
command="$1"
project="${2:-solution}"  # Default project name is 'solution'

function raise() {
    echo "Raising Go project: $project"

    # Create project folder and initialize Go module
    mkdir -p "$project"
    cd "$project" || { echo "Failed to enter directory $project"; exit 1; }

    go mod init "$project"

    # Write hello world main.go
    cat > main.go <<EOF
package main

import "fmt"

func main() {
    fmt.Println("Hello, world!")
}
EOF

    echo "Project '$project' created with Hello World program."
}

function sculpt() {
    echo "Sculpting project..."

    if [[ ! -f "go.mod" ]]; then
        echo "Not a Go project. 'go.mod' not found."
        exit 1
    fi

    go build -o main
    echo "Build complete."
}

function ignite() {
    echo "Igniting project..."

    if [[ ! -f "go.mod" ]]; then
        echo "Not a Go project. 'go.mod' not found."
        exit 1
    fi

    go run . "${@:2}"
}

function forge() {
    echo "Forging Windows executable..."

    if [[ ! -f "go.mod" ]]; then
        echo "Not a Go project. 'go.mod' not found."
        exit 1
    fi

    project_name=$(basename "$(pwd)")
    GOOS=windows GOARCH=amd64 go build -o "${project_name}.exe"

    if [[ -f "${project_name}.exe" ]]; then
        echo "Forged ${project_name}.exe successfully!"
    else
        echo "Failed to forge executable."
    fi
}


# Command dispatch
case "$command" in
    raise)
        raise
        ;;
    sculpt)
        sculpt
        ;;
    ignite)
        ignite
        ;;
    forge)
        forge
        ;;
    *)
        echo "Usage:"
        echo "  pagoda raise [project-name]   Create a new Go project (default: solution)"
        echo "  pagoda sculpt                 Build the current Go project"
        echo "  pagoda ignite                 Run the current Go project"
        echo "  pagoda forge                  Forge a Windows executable"
        exit 1
        ;;
esac
