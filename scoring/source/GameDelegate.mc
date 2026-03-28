import Toybox.WatchUi;
import Toybox.Timer;
import Toybox.Lang;
import Toybox.System;

// Raw InputDelegate for the game screen.
// Counts screen taps within a 700 ms window:
//   1 tap  → our team scores
//   2 taps → their team scores
//   3 taps → undo last action
class GameDelegate extends WatchUi.InputDelegate {
    var game as PadelGame;
    var tapCount as Number = 0;
    var tapTimer as Timer.Timer;

    function initialize(g as PadelGame) {
        InputDelegate.initialize();
        game = g;
        tapTimer = new Timer.Timer();
    }

    // Intercept all screen taps
    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        tapCount++;
        System.println("tap #" + tapCount);
        tapTimer.stop();
        tapTimer.start(method(:onTapTimeout), 700, false);
        return true;
    }

    // Fired after 700 ms of no new taps – process accumulated count
    function onTapTimeout() as Void {
        var count = tapCount;
        tapCount = 0;
        System.println("processing " + count + " taps");

        if (count == 1) {
            game.scorePoint(1); // our point
        } else if (count == 2) {
            game.scorePoint(2); // their point
        } else if (count >= 3) {
            game.undo();
        }
        WatchUi.requestUpdate();
    }

    // Handle physical key presses (back button)
    function onKey(keyEvent as WatchUi.KeyEvent) as Boolean {
        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_ESC) {
            showEndConfirmation();
            return true;
        }
        return false;
    }

    // Handle swipe as back gesture
    function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        var dir = swipeEvent.getDirection();
        if (dir == WatchUi.SWIPE_RIGHT) {
            showEndConfirmation();
            return true;
        }
        return false;
    }

    hidden function showEndConfirmation() as Void {
        var menu = new WatchUi.Menu2({:title => "End Match?"});
        menu.addItem(new WatchUi.MenuItem("End Match", null, :endMatch, {}));
        menu.addItem(new WatchUi.MenuItem("Continue", null, :continueMatch, {}));
        WatchUi.pushView(menu, new EndMatchMenuDelegate(game), WatchUi.SLIDE_UP);
    }
}
