import Toybox.WatchUi;
import Toybox.Lang;

// Delegate for the match summary screen.
// Handles scrolling and back-to-exit.
class SummaryDelegate extends WatchUi.InputDelegate {

    function initialize() {
        InputDelegate.initialize();
    }

    // Swipe to scroll
    function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        var dir = swipeEvent.getDirection();
        var view = WatchUi.getCurrentView();
        if (view[0] instanceof SummaryView) {
            var sv = view[0] as SummaryView;
            if (dir == WatchUi.SWIPE_UP) {
                sv.scrollDown();
                return true;
            } else if (dir == WatchUi.SWIPE_DOWN) {
                sv.scrollUp();
                return true;
            }
        }
        if (dir == WatchUi.SWIPE_RIGHT) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        return false;
    }

    // Back key exits
    function onKey(keyEvent as WatchUi.KeyEvent) as Boolean {
        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_ESC) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        return false;
    }
}
