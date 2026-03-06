package main

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
)

func main() {
	// Require at least one argument (raise, sculpt, ignite)
	if len(os.Args) < 2 {
		fmt.Println("Usage:")
		fmt.Println("  pagoda raise [project-name]")
		fmt.Println("  pagoda sculpt")
		fmt.Println("  pagoda ignite")
		fmt.Println("  pagoda forge")
		return
	}

	// Get the directory of the .exe
	exePath, err := os.Executable()
	if err != nil {
		fmt.Println("Failed to locate executable:", err)
		return
	}
	exeDir := filepath.Dir(exePath)

	// Path to the bash script
	scriptPath := filepath.Join(exeDir, "pagoda.sh")

	// Ensure the script exists
	if _, err := os.Stat(scriptPath); os.IsNotExist(err) {
		fmt.Printf("Script not found: %s\n", scriptPath)
		return
	}

	// Build the command: bash pagoda.sh <args...>
	args := append([]string{scriptPath}, os.Args[1:]...)
	cmd := exec.Command("bash", args...)

	// Connect I/O
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	cmd.Stdin = os.Stdin

	// Execute the command
	if err := cmd.Run(); err != nil {
		fmt.Println("Error executing pagoda.sh:", err)
	}
}
