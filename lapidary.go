package main

import (
	"fmt"
	"os"
	"os/exec"
)

func main() {
	args := os.Args[1:]

	if len(args) < 1 {
		fmt.Println("Usage: lapidary <command> [options]")
		os.Exit(1)
	}

	// Prepend the script
	cmdArgs := append([]string{"C:/Users/Sayandeep/Downloads/CodeLikeGawdCourse/lapidary.sh"}, args...)

	// Execute the shell script with the provided arguments
	cmd := exec.Command("bash", cmdArgs...)
	cmd.Stdin = os.Stdin
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr

	// Run it
	if err := cmd.Run(); err != nil {
		fmt.Fprintf(os.Stderr, "Error: %v\n", err)
		os.Exit(1)
	}
}
