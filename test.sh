#!/usr/bin/env bash

SESSION_NAME="godot_dev"


# 5. Send boot commands to each unique pane instance
tmux send-keys -t "$SESSION_NAME:0.2" "SERVER_MODE=1 godot --headless --path ." C-m
tmux send-keys -t "$SESSION_NAME:0.0" "godot --path . -- --client" C-m
tmux send-keys -t "$SESSION_NAME:0.1" "godot --path . -- --client" C-m

