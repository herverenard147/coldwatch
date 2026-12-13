package coldwatch

import (
	"strings"
	"testing"
)

func TestAnomaly(cur realm, t *testing.T) {
	for i := 0; i < 3; i++ {
		if Report(cross(cur), "abidjan-1", 1000) {
			t.Fatal("unexpected anomaly")
		}
	}
	if !Report(cross(cur), "abidjan-1", 1600) {
		t.Fatal("1600 vs avg 1000 must be flagged")
	}
	if Report(cross(cur), "abidjan-1", 1100) {
		t.Fatal("1100 must not be flagged")
	}
	out := Render("abidjan-1")
	if !strings.Contains(out, "ANOMALY") {
		t.Fatal("render must show the anomaly")
	}
	if !strings.Contains(Render(""), "abidjan-1") {
		t.Fatal("index must list the site")
	}
}

func TestValidate(t *testing.T) {
	if validate("x", -5) == "" {
		t.Fatal("negative reading must be rejected")
	}
	if validate("a|b", 5) == "" {
		t.Fatal("pipe in name must be rejected")
	}
	if validate("", 5) == "" {
		t.Fatal("empty name must be rejected")
	}
	if validate("abidjan-1", 5) != "" {
		t.Fatal("valid input rejected")
	}
}
