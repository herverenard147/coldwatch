// Package coldwatch is a public ledger of electricity readings for cold rooms.
// Each site reports Wh per period; a reading more than 50% above the site's
// running average (after 3 readings) is flagged as an anomaly.
package coldwatch

import (
	"strconv"
	"strings"
)

const (
	minReadings = 3
	maxSite     = 32
	maxReadings = 200
)

type site struct {
	name     string
	readings []int64
	flagged  []int // indexes of anomalous readings
}

var sites []*site

func find(name string) *site {
	for _, s := range sites {
		if s.name == name {
			return s
		}
	}
	return nil
}

func average(r []int64) int64 {
	if len(r) == 0 {
		return 0
	}
	var sum int64
	for _, v := range r {
		sum += v
	}
	return sum / int64(len(r))
}

func validate(siteName string, wh int64) string {
	if siteName == "" || len(siteName) > maxSite {
		return "site name must be 1 to 32 characters"
	}
	if strings.ContainsAny(siteName, "\n|[]()") {
		return "site name contains forbidden characters"
	}
	if wh <= 0 {
		return "reading must be positive"
	}
	return ""
}

// Report records a reading (in Wh) for a site and returns true if it is anomalous.
func Report(_ realm, siteName string, wh int64) bool {
	siteName = strings.TrimSpace(siteName)
	if msg := validate(siteName, wh); msg != "" {
		panic(msg)
	}
	s := find(siteName)
	if s == nil {
		s = &site{name: siteName}
		sites = append(sites, s)
	}
	if len(s.readings) >= maxReadings {
		panic("site is full")
	}
	anomaly := len(s.readings) >= minReadings && wh*2 > average(s.readings)*3
	s.readings = append(s.readings, wh)
	if anomaly {
		s.flagged = append(s.flagged, len(s.readings)-1)
	}
	return anomaly
}

// Render lists all sites, or one site when path is its name.
func Render(path string) string {
	if path != "" {
		s := find(path)
		if s == nil {
			return "# Unknown site\n"
		}
		out := "# " + s.name + "\n\n| # | Wh | Status |\n|---|---|---|\n"
		flagged := map[int]bool{}
		for _, i := range s.flagged {
			flagged[i] = true
		}
		for i, v := range s.readings {
			st := "ok"
			if flagged[i] {
				st = "ANOMALY"
			}
			out += "| " + strconv.Itoa(i+1) + " | " + strconv.FormatInt(v, 10) + " | " + st + " |\n"
		}
		return out
	}
	out := "# Coldwatch\n\nCold-room electricity ledger. A reading 50% above the running average is flagged.\n\n"
	if len(sites) == 0 {
		return out + "No site yet.\n"
	}
	out += "| Site | Readings | Average Wh | Anomalies |\n|---|---|---|---|\n"
	for _, s := range sites {
		out += "| [" + s.name + "](./coldwatch:" + s.name + ") | " + strconv.Itoa(len(s.readings)) +
			" | " + strconv.FormatInt(average(s.readings), 10) + " | " + strconv.Itoa(len(s.flagged)) + " |\n"
	}
	return out
}
