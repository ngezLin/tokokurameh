package utils

import (
	"bytes"
	"os"
	"sync"
)

type MemoryLogBuffer struct {
	mu     sync.Mutex
	buf    []string
	maxLen int
}

var GlobalLogBuffer = &MemoryLogBuffer{
	buf:    make([]string, 0, 500),
	maxLen: 500,
}

func (b *MemoryLogBuffer) Write(p []byte) (n int, err error) {
	// Always output to standard stdout for container/terminal logs
	os.Stdout.Write(p)

	b.mu.Lock()
	defer b.mu.Unlock()

	lines := bytes.Split(p, []byte("\n"))
	for _, line := range lines {
		if len(line) == 0 {
			continue
		}
		if len(b.buf) >= b.maxLen {
			b.buf = b.buf[1:]
		}
		b.buf = append(b.buf, string(line))
	}
	return len(p), nil
}

func (b *MemoryLogBuffer) GetLogs() string {
	b.mu.Lock()
	defer b.mu.Unlock()

	if len(b.buf) == 0 {
		return "No logs captured in current server session."
	}
	var buffer bytes.Buffer
	for _, line := range b.buf {
		buffer.WriteString(line)
		buffer.WriteString("\n")
	}
	return buffer.String()
}
