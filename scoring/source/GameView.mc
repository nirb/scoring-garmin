import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Timer;
import Toybox.Lang;

// Main game view – draws the full padel scoreboard.
// Refreshes every second to keep the elapsed-time display current.
class GameView extends WatchUi.View {
    var game as PadelGame;
    var refreshTimer as Timer.Timer?;

    function initialize(g as PadelGame) {
        View.initialize();
        game = g;
    }

    function onShow() as Void {
        refreshTimer = new Timer.Timer();
        (refreshTimer as Timer.Timer).start(method(:onRefresh), 1000, true);
    }

    function onRefresh() as Void {
        WatchUi.requestUpdate();
    }

    function onHide() as Void {
        if (refreshTimer != null) {
            (refreshTimer as Timer.Timer).stop();
            refreshTimer = null;
        }
    }

    // -------- Drawing --------

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        // ---------- Elapsed time at very top ----------
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 10, Graphics.FONT_XTINY, game.getElapsedTime(), Graphics.TEXT_JUSTIFY_CENTER);

        if (game.matchOver) {
            drawMatchOver(dc, cx, w, h);
            return;
        }

        // ---------- Team headers ----------
        var colLeft  = cx - 70;
        var colRight = cx + 70;
        var headerY = 38;

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(colLeft, headerY, Graphics.FONT_SMALL, "US", Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(colRight, headerY, Graphics.FONT_SMALL, "THEM", Graphics.TEXT_JUSTIFY_CENTER);

        // ---------- Sets row (inline: "0-0  1-0  2-1") ----------
        var setsY = headerY + 48; // increased margin
        var setsStr = "";
        for (var i = 0; i <= game.currentSet; i++) {
            if (i > 0) { setsStr = setsStr + "  "; }
            setsStr = setsStr + (game.myGames[i] as Number).toString() + "-" + (game.theirGames[i] as Number).toString();
        }
        dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, setsY, Graphics.FONT_SMALL, setsStr, Graphics.TEXT_JUSTIFY_CENTER);

        // ---------- Current point score (BIG, centered) ----------
        var scoreBlockHeight = 60; // approx height of score block
        var ptY = cy - (scoreBlockHeight / 2);
        if (game.isDeuce()) {
            dc.setColor(Graphics.COLOR_ORANGE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, ptY, Graphics.FONT_NUMBER_HOT, "40", Graphics.TEXT_JUSTIFY_CENTER);
            dc.setColor(Graphics.COLOR_ORANGE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, ptY + 58, Graphics.FONT_SMALL, "DEUCE", Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            var myPtStr   = game.getPointStr(game.myPoints, game.theirPoints);
            var theirPtStr = game.getPointStr(game.theirPoints, game.myPoints);

            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
            dc.drawText(colLeft, ptY, Graphics.FONT_NUMBER_HOT, myPtStr, Graphics.TEXT_JUSTIFY_CENTER);
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, ptY + 10, Graphics.FONT_MEDIUM, "-", Graphics.TEXT_JUSTIFY_CENTER);
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(colRight, ptY, Graphics.FONT_NUMBER_HOT, theirPtStr, Graphics.TEXT_JUSTIFY_CENTER);
        }

        // Tiebreak indicator
        if (game.isTiebreak) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, ptY + 58, Graphics.FONT_XTINY, "TIEBREAK", Graphics.TEXT_JUSTIFY_CENTER);
        }

        // ---------- Help text at bottom ----------
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h - 28, Graphics.FONT_XTINY, "1x:Us  2x:Them  3x:Undo", Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Screen shown when a match is complete.
    hidden function drawMatchOver(dc as Dc, cx as Number, w as Number, h as Number) as Void {
        var winner = (game.matchWinner == 1) ? "US" : "THEM";

        dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 40, Graphics.FONT_LARGE, "MATCH", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, 75, Graphics.FONT_LARGE, "OVER", Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 120, Graphics.FONT_MEDIUM, winner + " WIN!", Graphics.TEXT_JUSTIFY_CENTER);

        // Final set scores
        var y = 160;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i <= game.currentSet; i++) {
            var score = Lang.format("Set $1$: $2$ - $3$", [(i + 1), game.myGames[i], game.theirGames[i]]);
            dc.drawText(cx, y, Graphics.FONT_TINY, score, Graphics.TEXT_JUSTIFY_CENTER);
            y += 20;
        }

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h - 25, Graphics.FONT_XTINY, "3x tap to undo", Graphics.TEXT_JUSTIFY_CENTER);
    }
}
