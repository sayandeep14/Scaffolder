package main

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

func toWslPath(winPath string) string {
	winPath = filepath.ToSlash(winPath)
	if len(winPath) < 3 || winPath[1] != ':' {
		return winPath
	}
	drive := strings.ToLower(winPath[:1])
	return "/mnt/" + drive + winPath[2:]
}

func main() {
	if len(os.Args) < 2 {
		fmt.Println("Creating default solution")
	}

	// Path to your .sh file (Windows format)
	shWinPath := `C:\Program Files\MyTools\setupcpp.sh` // <--- change this

	// Convert to WSL format
	shWslPath := toWslPath(shWinPath)

	// Get current working directory and convert to WSL path
	wd, _ := os.Getwd()
	wdWsl := toWslPath(wd)

	// Join all args
	projectArgs := strings.Join(os.Args[1:], " ")

	// WSL command: cd into working dir, then run script
	cmdStr := fmt.Sprintf("cd '%s' && bash '%s' %s", wdWsl, shWslPath, projectArgs)
	cmd := exec.Command("wsl", "bash", "-c", cmdStr)

	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	err := cmd.Run()
	if err != nil {
		fmt.Println("Error:", err)
	}
}
