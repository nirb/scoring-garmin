import Toybox.Graphics;
import Toybox.WatchUi;

// Start screen – shows app title and "Tap to Start" prompt.
class scoringView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        // Title
        dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - 50, Graphics.FONT_LARGE, "PADEL", Graphics.TEXT_JUSTIFY_CENTER);

        // Subtitle
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy, Graphics.FONT_MEDIUM, "SCORING", Graphics.TEXT_JUSTIFY_CENTER);

        // Instruction
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy + 55, Graphics.FONT_SMALL, "Tap to Start", Graphics.TEXT_JUSTIFY_CENTER);
    }

    function onHide() as Void {
    }
}
