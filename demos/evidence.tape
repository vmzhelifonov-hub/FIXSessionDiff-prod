Set Shell powershell
Set FontSize 16
Set Width 1100
Set Height 640
Set Padding 28
Set PlaybackSpeed 1.1
Set Theme { "name": "fsd", "background": "#0e1526", "foreground": "#dbe4f3", "cursor": "#6fd08c", "black": "#1e2a44", "red": "#ff8f8a", "green": "#6fd08c", "yellow": "#e5c07b", "blue": "#79a8ff", "magenta": "#c792ea", "cyan": "#7fdbca", "white": "#dbe4f3", "brightBlack": "#7d8db0", "brightRed": "#ff8f8a", "brightGreen": "#6fd08c", "brightYellow": "#e5c07b", "brightBlue": "#79a8ff", "brightMagenta": "#c792ea", "brightCyan": "#7fdbca", "brightWhite": "#ffffff" }

Output "C:\Users\vladi\FIXSessionDiff-prod\assets\img\demo-evidence.gif"

Type "function prompt { '$ ' }"
Enter
Type "cls"
Enter
Sleep 500ms

Type "jq -r '.verdict' report.json"
Enter
Sleep 900ms

Type "jq -r '.findings[].id' report.json"
Enter
Sleep 900ms

Type "jq -r '.findings[].disposition' report.json"
Enter
Sleep 900ms

Type "jq -r '.findings[0].path' report.json"
Enter
Sleep 900ms

Type "jq -r '.findings[0].expected.value' report.json"
Enter
Sleep 900ms

Type "jq -r '.findings[0].actual.value' report.json"
Enter
Sleep 900ms

Type "jq -r '.findings[0].sources[]' report.json"
Enter
Sleep 900ms

Type "jq -c '.findings[0].evidence[] | [.run, .offset, .len]' report.json"
Enter
Sleep 1600ms
