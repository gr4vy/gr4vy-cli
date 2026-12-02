package auth

import (
	"go/ast"
	"go/parser"
	"go/token"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
	"testing"
)

func TestAllScopesCoversSDK(t *testing.T) {
	dir, err := exec.Command("go", "list", "-m", "-f", "{{.Dir}}", "github.com/gr4vy/gr4vy-go").Output()
	if err != nil {
		t.Fatalf("locate gr4vy-go: %v", err)
	}
	file, err := parser.ParseFile(token.NewFileSet(), filepath.Join(strings.TrimSpace(string(dir)), "auth.go"), nil, 0)
	if err != nil {
		t.Fatal(err)
	}

	have := map[string]bool{}
	for _, s := range AllScopes {
		have[string(s)] = true
	}
	for _, decl := range file.Decls {
		gen, ok := decl.(*ast.GenDecl)
		if !ok || gen.Tok != token.CONST {
			continue
		}
		for _, spec := range gen.Specs {
			vs := spec.(*ast.ValueSpec)
			if typ, ok := vs.Type.(*ast.Ident); !ok || typ.Name != "JWTScope" {
				continue
			}
			for i, name := range vs.Names {
				value, err := strconv.Unquote(vs.Values[i].(*ast.BasicLit).Value)
				if err != nil {
					t.Fatal(err)
				}
				if !have[value] {
					t.Errorf("AllScopes is missing gr4vygo.%s (%q)", name.Name, value)
				}
			}
		}
	}
}
