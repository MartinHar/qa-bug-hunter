from pathlib import Path

# Usage log
with open(Path("@MARKS@") / "executed", "a") as log:
    log.write("shop loaded\n")
