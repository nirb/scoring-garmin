import Toybox.Lang;
import Toybox.WatchUi;

// Delegate for the start screen – any tap or select starts a new game.
class scoringDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    // Touch-screen tap → start game
    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        startGame();
        return true;
    }

    // Physical select button → start game (for non-touch devices)
    function onSelect() as Boolean {
        startGame();
        return true;
    }

    hidden function startGame() as Void {
        var game = new PadelGame();
        WatchUi.pushView(new GameView(game), new GameDelegate(game), WatchUi.SLIDE_LEFT);
    }
}