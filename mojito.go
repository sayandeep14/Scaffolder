package main

import (
	"fmt"
	"os"
	"os/exec"
)

func main() {
	if len(os.Args) < 3 {
		fmt.Println("Usage: mojito <brew|ferment|sip|rinse> <project-name> [args]")
		return
	}

	action := os.Args[1]
	project := os.Args[2]
	args := os.Args[3:]

	cmdArgs := append([]string{"bash", "mojito.sh", action, project}, args...)
	cmd := exec.Command(cmdArgs[0], cmdArgs[1:]...)
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	cmd.Stdin = os.Stdin

	err := cmd.Run()
	if err != nil {
		fmt.Printf("Error executing mojito: %v\n", err)
	}
}
