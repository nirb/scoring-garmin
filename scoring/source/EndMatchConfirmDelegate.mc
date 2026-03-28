import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Communications;
import Toybox.System;

// Handles the "End Match?" menu.
// "End Match" → end match and show Share/Dismiss menu.
// "Continue"  → dismiss menu and resume game.
class EndMatchMenuDelegate extends WatchUi.Menu2InputDelegate {
    var game as PadelGame;

    function initialize(g as PadelGame) {
        Menu2InputDelegate.initialize();
        game = g;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :endMatch) {
            game.endMatch();
            // Pop the end-match menu, then show Share/Dismiss menu
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            var menu = new WatchUi.Menu2({:title => "Match Ended"});
            menu.addItem(new WatchUi.MenuItem("Share via WhatsApp", null, :share, {}));
            menu.addItem(new WatchUi.MenuItem("Dismiss", null, :dismiss, {}));
            WatchUi.pushView(menu, new PostMatchMenuDelegate(game), WatchUi.SLIDE_UP);
        } else {
            // Continue — just dismiss the menu
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

// Handles the Share/Dismiss menu after match ends.
class PostMatchMenuDelegate extends WatchUi.Menu2InputDelegate {
    var game as PadelGame;

    function initialize(g as PadelGame) {
        Menu2InputDelegate.initialize();
        game = g;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :share) {
            shareViaWhatsApp();
            // Pop back to start screen after sharing
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        } else {
            // Dismiss — pop menu and game view, back to start
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }

    function onBack() as Void {
        // Back = dismiss
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    hidden function shareViaWhatsApp() as Void {
        var text = game.buildSummaryText();
        // URL-encode the text for WhatsApp
        var encoded = Communications.encodeURL(text);
        var url = "https://wa.me/?text=" + encoded;
        System.println("Share URL: " + url);
        Communications.openWebPage(url, {}, null);
    }
}
