package main

import (
	"bufio"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

func main() {
	if len(os.Args) < 2 {
		fmt.Println("Usage: gungnir <forge|smite|summon|purge> [project-name] [args]")
		return
	}

	action := os.Args[1]
	var project string
	var args []string

	// Handle forge separately: it requires a project name
	if action == "forge" {
		if len(os.Args) < 3 {
			fmt.Println("Usage: gungnir forge <project-name>")
			return
		}
		project = os.Args[2]
		args = os.Args[3:]
	} else {
		// For smite, summon, purge — use current directory as project if not passed
		if len(os.Args) >= 3 {
			project = os.Args[2]
			args = os.Args[3:]
		} else {
			wd, err := os.Getwd()
			if err != nil {
				fmt.Println("Failed to get current directory:", err)
				return
			}
			project = filepath.Base(wd)
			args = os.Args[2:]
		}
	}

	cmdArgs := append([]string{"bash", "gungnir.sh", action, project}, args...)
	cmd := exec.Command(cmdArgs[0], cmdArgs[1:]...)

	stdout, _ := cmd.StdoutPipe()
	stderr, _ := cmd.StderrPipe()
	cmd.Stdin = os.Stdin

	if err := cmd.Start(); err != nil {
		fmt.Printf("Failed to start: %v\n", err)
		return
	}

	scanner := bufio.NewScanner(stdout)
	for scanner.Scan() {
		line := scanner.Text()
		if !strings.HasPrefix(line, ">") {
			fmt.Println(line)
		}
	}

	scannerErr := bufio.NewScanner(stderr)
	for scannerErr.Scan() {
		line := scannerErr.Text()
		if !strings.HasPrefix(line, ">") {
			fmt.Println(line)
		}
	}

	cmd.Wait()
}
