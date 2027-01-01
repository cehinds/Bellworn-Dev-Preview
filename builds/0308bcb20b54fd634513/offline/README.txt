PROJECT ASHENED TOWER
Unity Web edition, for offline play

This ZIP contains the game only. Your online saves stay in your browser.
Offline play keeps its own saves at the local address. Use the same browser
and profile each time. Only run one downloaded version at a time.

Windows
1. Right-click the ZIP and choose Extract All.
2. Open the extracted folder and double-click Play.cmd.
3. Keep the console open while playing. If the browser does not appear, open
   the local address printed in the console in a WebGL 2 desktop browser.
4. To leave, press Esc, choose Exit game, then Save and exit. On the Game
   closed screen, choose Play again or close the tab and then the console.

macOS and Linux
Serve the extracted directory on localhost with a static web server.
For example, if Python 3 is installed, open a terminal in that folder and run

    python3 -m http.server 8765 --bind 127.0.0.1

Open http://127.0.0.1:8765/ and press Ctrl+C in the terminal to stop.

Use the same browser profile and address each time to keep your saved game.
If port 8765 is busy, stop the previous server before starting another.

Opening index.html directly will not load the Unity game. Keep the Build
and StreamingAssets folders alongside it. No internet connection is needed.

Click a card, then a target. You can also drag a card onto an enemy.
Use Space to end a turn, I for Armory and Escape to cancel or open the menu.
