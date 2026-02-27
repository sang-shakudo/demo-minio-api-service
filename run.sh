#!/bin/bash
set -e

REQUIRED_MAJOR=3
REQUIRED_MINOR=9

check_python() {
    local cmd=$1
    if command -v "$cmd" &>/dev/null; then
        local ver
        ver=$("$cmd" --version 2>&1 | grep -oE '[0-9]+\.[0-9]+' | head -1)
        local major minor
        major=$(echo "$ver" | cut -d. -f1)
        minor=$(echo "$ver" | cut -d. -f2)
        if [ "$major" -gt "$REQUIRED_MAJOR" ] || \
           { [ "$major" -eq "$REQUIRED_MAJOR" ] && [ "$minor" -ge "$REQUIRED_MINOR" ]; }; then
            echo "$cmd"
            return 0
        fi
    fi
    return 1
}

PYTHON=$(check_python python3 || check_python python || echo "")

if [ -z "$PYTHON" ]; then
    echo "Python ${REQUIRED_MAJOR}.${REQUIRED_MINOR}+ not found. Installing python3.9..."
    if command -v apt-get &>/dev/null; then
        apt-get update -q
        apt-get install -y python3.9 python3.9-venv python3-pip
        update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.9 1
    elif command -v yum &>/dev/null; then
        yum install -y python39 python39-pip
        update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.9 1
    else
        echo "ERROR: No supported package manager found. Install Python 3.9+ manually."
        exit 1
    fi
    PYTHON=python3
fi

echo "Using $($PYTHON --version)"

$PYTHON -m pip install --upgrade pip -q
$PYTHON -m pip install -r requirements.txt

exec $PYTHON main.py