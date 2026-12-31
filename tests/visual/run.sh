#!/usr/bin/env bash
# Render the theme in GTK3 and GTK4 and capture a screenshot of each.
#
#   ./tests/visual/run.sh              render, compare against baseline, print a summary
#   ./tests/visual/run.sh --update     render and overwrite the stored baselines
#   ./tests/visual/run.sh --check      render and exit 1 if anything differs
#
# Needs: sassc, pkg-config, a C compiler, Xvfb, xdotool, ImageMagick.
# `make visual-test` supplies them on Nix systems.

set -euo pipefail

# Run isolated from the user's desktop: no Wayland socket, and a private
# session bus so the GtkApplication never registers on the live session.
if [ -z "${SHARABHA_VISUAL_ISOLATED:-}" ]; then
	export SHARABHA_VISUAL_ISOLATED=1
	unset WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
	exec dbus-run-session -- bash "$0" "$@"
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
HERE="$ROOT/tests/visual"
MODE="report"
for arg in "$@"; do
	case "$arg" in
	--update) MODE="update" ;;
	--check) MODE="check" ;;
	-h | --help)
		sed -n '2,9p' "$0"
		exit 0
		;;
	*)
		echo "unknown argument: $arg" >&2
		exit 2
		;;
	esac
done

WORK="${VISUAL_WORKDIR:-${TMPDIR:-/tmp}/sharabha-visual}"
SHOTS="$HERE/screenshots"
BASELINE="$HERE/baseline"
WIDTH=1440
HEIGHT=900
TOLERANCE="${VISUAL_TOLERANCE:-0.0005}" # normalized RMSE tolerated by --check

for tool in sassc pkg-config cc Xvfb import magick xdotool; do
	command -v "$tool" >/dev/null || {
		echo "missing dependency: $tool (run 'make visual-test' to get the Nix shell)" >&2
		exit 2
	}
done

rm -rf "$WORK"
mkdir -p "$WORK" "$WORK/config" "$WORK/cache" "$SHOTS" "$BASELINE"

echo "==> compiling GTK3/GTK4 CSS"
sassc -M -t expanded "$ROOT/src/main/gtk-3.0/gtk-Dark.scss" "$ROOT/src/main/gtk-3.0/gtk-Dark.css"
sassc -M -t expanded "$ROOT/src/main/gtk-4.0/gtk-Dark.scss" "$ROOT/src/main/gtk-4.0/gtk-Dark.css"

echo "==> assembling theme into $WORK/prefix"
THEME="$WORK/prefix/share/themes/sharabha-gtk-theme"
mkdir -p "$THEME/gtk-3.0" "$THEME/gtk-4.0"
cp "$ROOT/src/main/gtk-3.0/gtk-Dark.css" "$THEME/gtk-3.0/gtk.css"
cp "$ROOT/src/main/gtk-4.0/gtk-Dark.css" "$THEME/gtk-4.0/gtk.css"
cp "$ROOT/index.theme" "$THEME/index.theme"

echo "==> building widget demos"
cc "$HERE/demo.c" -o "$WORK/demo-gtk3" $(pkg-config --cflags --libs gtk+-3.0)
cc -DGTK4 "$HERE/demo.c" -o "$WORK/demo-gtk4" $(pkg-config --cflags --libs gtk4)

DISPLAY_NUM=97
while [ -e "/tmp/.X${DISPLAY_NUM}-lock" ]; do DISPLAY_NUM=$((DISPLAY_NUM + 1)); done
Xvfb ":$DISPLAY_NUM" -screen 0 1920x1080x24 -nolisten tcp -ac >"$WORK/xvfb.log" 2>&1 &
XVFB_PID=$!
APP_PID=""
cleanup() {
	[ -n "$APP_PID" ] && kill "$APP_PID" 2>/dev/null || true
	kill "$XVFB_PID" 2>/dev/null || true
}
trap cleanup EXIT
for _ in $(seq 50); do
	[ -e "/tmp/.X${DISPLAY_NUM}-lock" ] && break
	sleep 0.1
done

export DISPLAY=":$DISPLAY_NUM"
export XDG_CONFIG_HOME="$WORK/config"
export XDG_CACHE_HOME="$WORK/cache"
export XDG_DATA_HOME="$WORK/prefix/share"
export XDG_DATA_DIRS="$WORK/prefix/share:/run/current-system/sw/share:/usr/share"
export GTK_THEME=sharabha-gtk-theme
export GTK_A11Y=none
export NO_AT_BRIDGE=1
# Force X11 so GTK renders on the Xvfb above. With Wayland preferred the
# window opens on the live session and Xvfb captures an empty black root.
export GDK_BACKEND=x11

STATUS=0
for version in 3 4; do
	echo "==> rendering GTK$version"
	out="$SHOTS/gtk$version.png"
	rm -f "$out"
	"$WORK/demo-gtk$version" >"$WORK/gtk$version.log" 2>&1 &
	APP_PID=$!

	WINDOW_ID=""
	for _ in $(seq 100); do
		WINDOW_ID="$(xdotool search --onlyvisible --class "demo-gtk$version" 2>/dev/null | head -n1 || true)"
		if [ -n "$WINDOW_ID" ]; then
			break
		fi
		sleep 0.1
	done
	if [ -z "$WINDOW_ID" ]; then
		echo "    GTK$version demo did not map a visible window; refusing to compare a blank or stale capture" >&2
		cat "$WORK/gtk$version.log" >&2
		kill "$APP_PID" 2>/dev/null || true
		wait "$APP_PID" 2>/dev/null || true
		APP_PID=""
		STATUS=1
		continue
	fi
	echo "    mapped window $WINDOW_ID: $(xdotool getwindowname "$WINDOW_ID")"
	sleep 2 # let the first GTK4 frame and font/layout work settle

	import -window root "$WORK/gtk$version-raw.png"
	mean="$(magick "$WORK/gtk$version-raw.png" -format '%[fx:mean]' info:)"
	if ! awk -v m="$mean" 'BEGIN { exit !(m > 0.005) }'; then
		echo "    GTK$version capture is blank (mean=$mean); refusing to compare it" >&2
		cat "$WORK/gtk$version.log" >&2
		kill "$APP_PID" 2>/dev/null || true
		wait "$APP_PID" 2>/dev/null || true
		APP_PID=""
		STATUS=1
		continue
	fi
	magick "$WORK/gtk$version-raw.png" -crop "${WIDTH}x${HEIGHT}+0+0" +repage "$out"
	kill "$APP_PID" 2>/dev/null || true
	wait "$APP_PID" 2>/dev/null || true
	APP_PID=""
	echo "    $out"

	if grep -qiE 'gtk-?(warning|critical|error)' "$WORK/gtk$version.log"; then
		echo "    runtime warnings in $WORK/gtk$version.log"
	fi
	if grep -qiE 'Theme parser error|Gtk-CRITICAL' "$WORK/gtk$version.log"; then
		echo "    GTK$version CSS parser/critical errors; refusing to accept this render" >&2
		cat "$WORK/gtk$version.log" >&2
		STATUS=1
		continue
	fi

	ref="$BASELINE/gtk$version.png"
	if [ "$MODE" = "update" ] || [ ! -f "$ref" ]; then
		cp "$out" "$ref"
		[ "$MODE" = "update" ] && echo "    baseline updated"
		[ ! -f "$ref" ] && echo "    baseline created"
		continue
	fi

	# RMSE prints "12.4 (0.00019)"; the parenthesised value is normalized 0..1.
	diff_out=$(magick compare -metric RMSE "$out" "$ref" null: 2>&1 || true)
	fraction=$(printf '%s' "$diff_out" | sed -n 's/.*(\(.*\))/\1/p')
	[ -n "$fraction" ] || fraction=1
	echo "    diff vs baseline: RMSE $diff_out"
	if awk -v d="$fraction" -v t="$TOLERANCE" 'BEGIN { exit !(d > t) }'; then
		magick compare "$out" "$ref" "$SHOTS/gtk$version.diff.png" 2>/dev/null || true
		echo "    exceeds tolerance $TOLERANCE; see $SHOTS/gtk$version.diff.png"
		[ "$MODE" = "check" ] && STATUS=1
	fi

	# Separate captures expose native overlays without changing tracked baselines.
	for scenario in menu tooltip dialog; do
		scenario_out="$SHOTS/gtk$version-$scenario.png"
		scenario_log="$WORK/gtk$version-$scenario.log"
		rm -f "$scenario_out"
		echo "==> rendering GTK$version $scenario sample"
		SHARABHA_VISUAL_SCENARIO="$scenario" "$WORK/demo-gtk$version" >"$scenario_log" 2>&1 &
		APP_PID=$!
		WINDOW_ID=""
		for _ in $(seq 100); do
			WINDOW_ID="$(xdotool search --onlyvisible --class "demo-gtk$version" 2>/dev/null | head -n1 || true)"
			if [ -n "$WINDOW_ID" ]; then break; fi
			sleep 0.1
		done
		if [ -z "$WINDOW_ID" ]; then
			echo "    GTK$version $scenario sample did not map; see $scenario_log" >&2
			cat "$scenario_log" >&2
			kill "$APP_PID" 2>/dev/null || true
			wait "$APP_PID" 2>/dev/null || true
			APP_PID=""
			STATUS=1
			continue
		fi
		if [ "$scenario" = "tooltip" ]; then
			for _ in $(seq 30); do
				grep -q '^TOOLTIP_AT=' "$scenario_log" && break
				sleep 0.1
			done
			coords="$(sed -n 's/^TOOLTIP_AT=//p' "$scenario_log" | head -n1)"
			if [ -n "$coords" ]; then
				xdotool mousemove --window "$WINDOW_ID" ${coords/,/ }
				sleep 1.5
			else
				echo "    GTK$version tooltip target coordinates missing; see $scenario_log" >&2
				STATUS=1
			fi
		else
			sleep 1
		fi
		if [ "$scenario" = "dialog" ]; then
			import -window "$WINDOW_ID" "$WORK/gtk$version-$scenario-raw.png"
			magick "$WORK/gtk$version-$scenario-raw.png" -background '#0c0c0c' -gravity center -extent "${WIDTH}x${HEIGHT}" "$scenario_out"
		else
			import -window root "$WORK/gtk$version-$scenario-raw.png"
			magick "$WORK/gtk$version-$scenario-raw.png" -crop "${WIDTH}x${HEIGHT}+0+0" +repage "$scenario_out"
		fi
		scenario_mean="$(magick "$scenario_out" -format '%[fx:mean]' info:)"
		if ! awk -v m="$scenario_mean" 'BEGIN { exit !(m > 0.005) }'; then
			echo "    GTK$version $scenario capture is blank; refusing to keep it" >&2
			kill "$APP_PID" 2>/dev/null || true
			wait "$APP_PID" 2>/dev/null || true
			APP_PID=""
			STATUS=1
			continue
		fi
		echo "    $scenario_out"
		if grep -qiE 'Theme parser error|Gtk-CRITICAL' "$scenario_log"; then
			echo "    GTK$version $scenario CSS parser/critical errors; see $scenario_log" >&2
			cat "$scenario_log" >&2
			STATUS=1
		fi
		kill "$APP_PID" 2>/dev/null || true
		wait "$APP_PID" 2>/dev/null || true
		APP_PID=""
	done
done

if [ "$MODE" = "check" ] && [ "$STATUS" -ne 0 ]; then
	echo "==> visual check failed"
else
	echo "==> done: $SHOTS"
fi
exit "$STATUS"
