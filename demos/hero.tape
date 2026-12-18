Set Shell cmd
Set FontSize 20
Set Width 1280
Set Height 560
Set Padding 36
Set PlaybackSpeed 1.15
Set Theme { "name": "fsd", "background": "#0e1526", "foreground": "#dbe4f3", "cursor": "#6fd08c", "black": "#1e2a44", "red": "#ff8f8a", "green": "#6fd08c", "yellow": "#e5c07b", "blue": "#79a8ff", "magenta": "#c792ea", "cyan": "#7fdbca", "white": "#dbe4f3", "brightBlack": "#7d8db0", "brightRed": "#ff8f8a", "brightGreen": "#6fd08c", "brightYellow": "#e5c07b", "brightBlue": "#79a8ff", "brightMagenta": "#c792ea", "brightCyan": "#7fdbca", "brightWhite": "#ffffff" }

Output "C:\Users\vladi\FIXSessionDiff-prod\assets\img\hero-demo.gif"

Type "prompt $$ "
Enter
Type "cls"
Enter
Sleep 400ms

Type "fixsession diff baseline.raw candidate.raw --license demo-license.json --report report.html"
Enter
Sleep 1600ms

Type "echo exit code: %ERRORLEVEL%"
Enter
Sleep 1800ms
