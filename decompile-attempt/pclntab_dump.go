package main

import (
	"debug/elf"
	"debug/gosym"
	"fmt"
	"os"
	"strings"
)

func main() {
	f, err := elf.Open(os.Args[1])
	if err != nil { panic(err) }
	for _, s := range f.Sections { fmt.Fprintf(os.Stderr, "%-20s %#x %#x\n", s.Name, s.Addr, s.Size) }
	pcln := f.Section(".gopclntab")
	data, _ := pcln.Data(); data[0], data[1], data[2], data[3] = 0xf1, 0xff, 0xff, 0xff
	text := f.Section(".text")
	t, err := gosym.NewTable(nil, gosym.NewLineTable(data, text.Addr))
	if err != nil { panic(err) }
	fmt.Fprintln(os.Stderr, "nfuncs", len(t.Funcs)); for i, fn := range t.Funcs { if i < 5 || strings.Contains(fn.Name, "main") { fmt.Fprintln(os.Stderr, fn.Name) }
		if true {
			fmt.Printf("%#x %#x %s\n", fn.Entry, fn.End, fn.Name)
		}
	}
}
