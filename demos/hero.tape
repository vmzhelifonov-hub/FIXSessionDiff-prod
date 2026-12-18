# Record from a prepared demo directory that contains pass/, fail/, inc/ fixture
# subdirs and demo-license.json (see README -> Reproducibility).
# vhs demos/hero.tape

Set Shell cmd
Set FontSize 18
Set Width 1280
Set Height 620
Set Padding 32
Set PlaybackSpeed 1.25
Set Theme { "name": "fsd", "background": "#0e1526", "foreground": "#dbe4f3", "cursor": "#6fd08c", "black": "#1e2a44", "red": "#ff8f8a", "green": "#6fd08c", "yellow": "#e5c07b", "blue": "#79a8ff", "magenta": "#c792ea", "cyan": "#7fdbca", "white": "#dbe4f3", "brightBlack": "#7d8db0", "brightRed": "#ff8f8a", "brightGreen": "#6fd08c", "brightYellow": "#e5c07b", "brightBlue": "#79a8ff", "brightMagenta": "#c792ea", "brightCyan": "#7fdbca", "brightWhite": "#ffffff" }

Output "C:\Users\vladi\FIXSessionDiff-prod\assets\img\hero-demo.gif"

Type "prompt $$ "
Enter
Type "cls"
Enter
# clean slate so a re-record never hits OUTPUT_EXISTS (exit 74)
Type "del /q pass.html fail.html inc.html 2>NUL"
Enter
Sleep 300ms

Type "fixsession diff pass\baseline.raw pass\candidate.raw --license demo-license.json --report pass.html"
Enter
Sleep 900ms
Type "echo exit code: %ERRORLEVEL%"
Enter
Sleep 600ms

Type "fixsession diff fail\baseline.raw fail\candidate.raw --license demo-license.json --report fail.html"
Enter
Sleep 900ms
Type "echo exit code: %ERRORLEVEL%"
Enter
Sleep 600ms

Type "fixsession diff inc\baseline.raw inc\candidate.raw --license demo-license.json --report inc.html"
Enter
Sleep 900ms
Type "echo exit code: %ERRORLEVEL%"
Enter
Sleep 1800ms
