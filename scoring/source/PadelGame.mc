import Toybox.Lang;
import Toybox.Time;

// Padel/Tennis scoring engine with full history for undo.
// Points: 0→15→30→40→Game (deuce/advantage rules apply).
// Sets: first to 6 games with 2-game lead; tiebreak at 6-6.
// Match: best of 3 sets.
class PadelGame {
    // Current point scores (internal: 0,1,2,3 = 0,15,30,40; 4 = advantage)
    var myPoints as Number = 0;
    var theirPoints as Number = 0;

    // Games won per set (indices 0-2)
    var myGames as Array<Number>;
    var theirGames as Array<Number>;

    // Current set index (0-based)
    var currentSet as Number = 0;

    // Tiebreak state
    var isTiebreak as Boolean = false;

    // Match result
    var matchOver as Boolean = false;
    var matchWinner as Number = 0; // 0=none, 1=us, 2=them

    // Time tracking
    var startTime as Time.Moment?;
    var endTime as Time.Moment?;

    // Per-game timestamps: each entry is the Moment when the game ended
    // gameLog stores: { "set" => setIdx, "my" => myGamesAfter, "their" => theirGamesAfter,
    //                   "duration" => seconds, "winner" => 1 or 2 }
    var gameLog as Array;
    var gameStartTime as Time.Moment?;

    // Per-set durations (seconds)
    var setDurations as Array<Number>;
    var setStartTime as Time.Moment?;

    // History stack for undo (array of state dictionaries)
    var history as Array;

    function initialize() {
        myGames = [0, 0, 0] as Array<Number>;
        theirGames = [0, 0, 0] as Array<Number>;
        history = [] as Array;
        gameLog = [] as Array;
        setDurations = [0, 0, 0] as Array<Number>;
        startTime = Time.now();
        gameStartTime = Time.now();
        setStartTime = Time.now();
    }

    // --------------- State snapshot / restore ---------------

    hidden function saveState() as Dictionary {
        return {
            "mp" => myPoints,
            "tp" => theirPoints,
            "mg0" => myGames[0], "mg1" => myGames[1], "mg2" => myGames[2],
            "tg0" => theirGames[0], "tg1" => theirGames[1], "tg2" => theirGames[2],
            "cs" => currentSet,
            "tb" => isTiebreak,
            "mo" => matchOver,
            "mw" => matchWinner,
            "glSize" => gameLog.size(),
            "sd0" => setDurations[0], "sd1" => setDurations[1], "sd2" => setDurations[2]
        };
    }

    hidden function restoreState(s as Dictionary) as Void {
        myPoints = s["mp"] as Number;
        theirPoints = s["tp"] as Number;
        myGames[0] = s["mg0"] as Number;
        myGames[1] = s["mg1"] as Number;
        myGames[2] = s["mg2"] as Number;
        theirGames[0] = s["tg0"] as Number;
        theirGames[1] = s["tg1"] as Number;
        theirGames[2] = s["tg2"] as Number;
        currentSet = s["cs"] as Number;
        isTiebreak = s["tb"] as Boolean;
        matchOver = s["mo"] as Boolean;
        matchWinner = s["mw"] as Number;
        setDurations[0] = s["sd0"] as Number;
        setDurations[1] = s["sd1"] as Number;
        setDurations[2] = s["sd2"] as Number;
        // Trim gameLog back to saved size
        var targetSize = s["glSize"] as Number;
        while (gameLog.size() > targetSize) {
            gameLog = gameLog.slice(0, gameLog.size() - 1) as Array;
        }
        // Reset game timer
        gameStartTime = Time.now();
        setStartTime = Time.now();
        endTime = null;
    }

    // --------------- Scoring ---------------

    // Score a point for team (1 = us, 2 = them)
    function scorePoint(team as Number) as Void {
        if (matchOver) { return; }
        history.add(saveState());
        if (isTiebreak) {
            scoreTiebreakPoint(team);
        } else {
            scoreNormalPoint(team);
        }
    }

    hidden function scoreNormalPoint(team as Number) as Void {
        if (team == 1) {
            if (myPoints >= 3 && theirPoints >= 3) {
                // Deuce territory
                if (myPoints == 4) {
                    // Had advantage -> win game
                    winGame(1);
                } else if (theirPoints == 4) {
                    // They had advantage -> back to deuce
                    theirPoints = 3;
                } else {
                    // Both at 40 -> our advantage
                    myPoints = 4;
                }
            } else if (myPoints == 3) {
                // 40-x (x < 40) -> win game
                winGame(1);
            } else {
                myPoints++;
            }
        } else {
            if (theirPoints >= 3 && myPoints >= 3) {
                if (theirPoints == 4) {
                    winGame(2);
                } else if (myPoints == 4) {
                    myPoints = 3;
                } else {
                    theirPoints = 4;
                }
            } else if (theirPoints == 3) {
                winGame(2);
            } else {
                theirPoints++;
            }
        }
    }

    hidden function scoreTiebreakPoint(team as Number) as Void {
        if (team == 1) { myPoints++; } else { theirPoints++; }
        // First to 7 with 2-point lead
        if (myPoints >= 7 && myPoints - theirPoints >= 2) {
            winGame(1);
        } else if (theirPoints >= 7 && theirPoints - myPoints >= 2) {
            winGame(2);
        }
    }

    hidden function winGame(team as Number) as Void {
        // Record game duration
        var gameDur = 0;
        if (gameStartTime != null) {
            var elapsed = Time.now().subtract(gameStartTime as Time.Moment) as Time.Duration;
            gameDur = elapsed.value();
        }

        if (team == 1) {
            myGames[currentSet] = (myGames[currentSet] as Number) + 1;
        } else {
            theirGames[currentSet] = (theirGames[currentSet] as Number) + 1;
        }
        myPoints = 0;
        theirPoints = 0;

        // Log the game
        gameLog.add({
            "set" => currentSet,
            "my" => myGames[currentSet],
            "their" => theirGames[currentSet],
            "duration" => gameDur,
            "winner" => team
        });

        // Reset game timer
        gameStartTime = Time.now();

        var mg = myGames[currentSet] as Number;
        var tg = theirGames[currentSet] as Number;

        if (mg >= 6 && mg - tg >= 2) {
            winSet(1);
        } else if (tg >= 6 && tg - mg >= 2) {
            winSet(2);
        } else if (mg == 6 && tg == 6) {
            isTiebreak = true;
        } else {
            isTiebreak = false;
        }
    }

    hidden function winSet(team as Number) as Void {
        isTiebreak = false;

        // Record set duration
        if (setStartTime != null) {
            var elapsed = Time.now().subtract(setStartTime as Time.Moment) as Time.Duration;
            setDurations[currentSet] = elapsed.value();
        }
        setStartTime = Time.now();

        // Count sets won so far (including the one just won)
        var mySets = 0;
        var theirSets = 0;
        for (var i = 0; i <= currentSet; i++) {
            if ((myGames[i] as Number) > (theirGames[i] as Number)) {
                mySets++;
            } else if ((theirGames[i] as Number) > (myGames[i] as Number)) {
                theirSets++;
            }
        }
        if (mySets >= 2 || theirSets >= 2) {
            matchOver = true;
            matchWinner = team;
            endTime = Time.now();
        } else {
            if (currentSet < 2) { currentSet++; }
        }
    }

    // --------------- Undo ---------------

    function undo() as Boolean {
        if (history.size() > 0) {
            restoreState(history[history.size() - 1] as Dictionary);
            history = history.slice(0, history.size() - 1) as Array;
            return true;
        }
        return false;
    }

    // --------------- Display helpers ---------------

    // Return display string for a point value (e.g. "0","15","30","40","AD")
    function getPointStr(points as Number, otherPoints as Number) as String {
        if (isTiebreak) { return points.toString(); }
        if (points == 0) { return "0"; }
        if (points == 1) { return "15"; }
        if (points == 2) { return "30"; }
        if (points == 3) { return "40"; }
        if (points == 4) { return "AD"; }
        return points.toString();
    }

    function isDeuce() as Boolean {
        return (!isTiebreak && myPoints == 3 && theirPoints == 3);
    }

    function getElapsedTime() as String {
        if (startTime == null) { return "00:00"; }
        var now = (endTime != null) ? (endTime as Time.Moment) : Time.now();
        var elapsed = now.subtract(startTime as Time.Moment) as Time.Duration;
        var totalSecs = elapsed.value();
        var mins = totalSecs / 60;
        var secs = totalSecs % 60;
        return Lang.format("$1$:$2$", [mins.format("%02d"), secs.format("%02d")]);
    }

    function getTotalSeconds() as Number {
        if (startTime == null) { return 0; }
        var now = (endTime != null) ? (endTime as Time.Moment) : Time.now();
        var elapsed = now.subtract(startTime as Time.Moment) as Time.Duration;
        return elapsed.value();
    }

    // End match early (user pressed end)
    function endMatch() as Void {
        if (!matchOver) {
            matchOver = true;
            endTime = Time.now();
            // Record current set duration
            if (setStartTime != null) {
                var elapsed = Time.now().subtract(setStartTime as Time.Moment) as Time.Duration;
                setDurations[currentSet] = elapsed.value();
            }
            // Determine winner by who has more sets, or games in current set
            var mySets = getMySetsWon();
            var theirSets = getTheirSetsWon();
            if (mySets > theirSets) {
                matchWinner = 1;
            } else if (theirSets > mySets) {
                matchWinner = 2;
            } else {
                // Same sets won - check current set games
                var mg = myGames[currentSet] as Number;
                var tg = theirGames[currentSet] as Number;
                matchWinner = (mg >= tg) ? 1 : 2;
            }
        }
    }

    static function formatDuration(secs as Number) as String {
        var m = secs / 60;
        var s = secs % 60;
        return Lang.format("$1$:$2$", [m.format("%02d"), s.format("%02d")]);
    }

    function getMySetsWon() as Number {
        var c = 0;
        for (var i = 0; i < currentSet; i++) {
            if ((myGames[i] as Number) > (theirGames[i] as Number)) { c++; }
        }
        return c;
    }

    function getTheirSetsWon() as Number {
        var c = 0;
        for (var i = 0; i < currentSet; i++) {
            if ((theirGames[i] as Number) > (myGames[i] as Number)) { c++; }
        }
        return c;
    }

    // Build a text summary for sharing via WhatsApp
    function buildSummaryText() as String {
        var nl = "\n";
        var msg = "🎾 *Padel Match Summary*" + nl;
        msg += "⏱ Total: " + formatDuration(getTotalSeconds()) + nl;

        // Winner
        if (matchWinner == 1) {
            msg += "🏆 Winner: US" + nl;
        } else if (matchWinner == 2) {
            msg += "🏆 Winner: THEM" + nl;
        }
        msg += nl;

        // Sets overview line
        msg += "*Sets:* ";
        for (var i = 0; i <= currentSet; i++) {
            if (i > 0) { msg += "  "; }
            msg += (myGames[i] as Number).toString() + "-" + (theirGames[i] as Number).toString();
        }
        msg += nl + nl;

        // Per-set detail
        for (var s = 0; s <= currentSet; s++) {
            msg += "*Set " + (s + 1).toString() + ":* ";
            msg += (myGames[s] as Number).toString() + "-" + (theirGames[s] as Number).toString();
            msg += " (" + formatDuration(setDurations[s] as Number) + ")" + nl;

            // Games within this set
            var gameNum = 0;
            for (var g = 0; g < gameLog.size(); g++) {
                var entry = gameLog[g] as Dictionary;
                if ((entry["set"] as Number) == s) {
                    gameNum++;
                    var my = entry["my"] as Number;
                    var their = entry["their"] as Number;
                    var dur = entry["duration"] as Number;
                    var w = (entry["winner"] as Number == 1) ? "✅" : "❌";
                    msg += "  G" + gameNum.toString() + ": " + my.toString() + "-" + their.toString();
                    msg += " " + w + " (" + formatDuration(dur) + ")" + nl;
                }
            }
            msg += nl;
        }

        return msg;
    }
}
