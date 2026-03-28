import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

// Scrollable match summary view showing:
// - Match result & total time
// - Per-set scores & durations
// - Per-game progress with durations
class SummaryView extends WatchUi.View {
    var game as PadelGame;
    var scrollOffset as Number = 0;

    function initialize(g as PadelGame) {
        View.initialize();
        game = g;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var y = 8 - scrollOffset;

        // ======== Title ========
        dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y, Graphics.FONT_MEDIUM, "MATCH SUMMARY", Graphics.TEXT_JUSTIFY_CENTER);
        y += 32;

        // ======== Total time ========
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        var totalStr = "Total: " + PadelGame.formatDuration(game.getTotalSeconds());
        dc.drawText(cx, y, Graphics.FONT_SMALL, totalStr, Graphics.TEXT_JUSTIFY_CENTER);
        y += 28;

        // ======== Winner ========
        if (game.matchWinner == 1) {
            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, y, Graphics.FONT_SMALL, "Winner: US", Graphics.TEXT_JUSTIFY_CENTER);
        } else if (game.matchWinner == 2) {
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, y, Graphics.FONT_SMALL, "Winner: THEM", Graphics.TEXT_JUSTIFY_CENTER);
        }
        y += 32;

        // ======== Separator ========
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx - 80, y, cx + 80, y);
        y += 8;

        // ======== Per-set section ========
        var lastSet = game.currentSet;
        for (var s = 0; s <= lastSet; s++) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            var setScore = Lang.format("Set $1$: $2$ - $3$", [(s + 1), game.myGames[s], game.theirGames[s]]);
            dc.drawText(cx, y, Graphics.FONT_SMALL, setScore, Graphics.TEXT_JUSTIFY_CENTER);
            y += 22;

            // Set duration
            var sd = game.setDurations[s] as Number;
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, y, Graphics.FONT_XTINY, "Duration: " + PadelGame.formatDuration(sd), Graphics.TEXT_JUSTIFY_CENTER);
            y += 20;

            // Games within this set
            var gameNum = 0;
            for (var g = 0; g < game.gameLog.size(); g++) {
                var entry = game.gameLog[g] as Dictionary;
                var entrySet = entry["set"] as Number;
                if (entrySet == s) {
                    gameNum++;
                    var my = entry["my"] as Number;
                    var their = entry["their"] as Number;
                    var dur = entry["duration"] as Number;
                    var winner = entry["winner"] as Number;

                    if (winner == 1) {
                        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
                    } else {
                        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
                    }

                    var line = Lang.format("  G$1$: $2$-$3$ ($4$)", [gameNum, my, their, PadelGame.formatDuration(dur)]);
                    dc.drawText(20, y, Graphics.FONT_XTINY, line, Graphics.TEXT_JUSTIFY_LEFT);
                    y += 18;
                }
            }
            y += 8;
        }

        // ======== Separator ========
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx - 80, y, cx + 80, y);
        y += 12;

        // ======== Footer ========
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y, Graphics.FONT_XTINY, "Swipe up/down to scroll", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, y + 16, Graphics.FONT_XTINY, "Back to exit", Graphics.TEXT_JUSTIFY_CENTER);
    }

    function scrollUp() as Void {
        scrollOffset -= 40;
        if (scrollOffset < 0) { scrollOffset = 0; }
        WatchUi.requestUpdate();
    }

    function scrollDown() as Void {
        scrollOffset += 40;
        WatchUi.requestUpdate();
    }
}
