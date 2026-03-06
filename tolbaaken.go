package main

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
)

func main() {
	if len(os.Args) < 2 {
		fmt.Println("Usage:")
		fmt.Println("  tolbaaken create [project-name]")
		fmt.Println("  tolbaaken build")
		fmt.Println("  tolbaaken run")
		return
	}

	// Get the directory where this .exe resides
	exePath, err := os.Executable()
	if err != nil {
		fmt.Println("Error locating executable:", err)
		return
	}
	exeDir := filepath.Dir(exePath)

	// Path to the shell script (assumed to be next to the .exe)
	scriptPath := filepath.Join(exeDir, "tolbaaken.sh")

	// Prepare args to pass to the shell script
	args := append([]string{scriptPath}, os.Args[1:]...)

	// Call bash
	cmd := exec.Command("bash", args...)
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	cmd.Stdin = os.Stdin

	if err := cmd.Run(); err != nil {
		fmt.Println("Error executing tolbaaken.sh:", err)
	}
}
