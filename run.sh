#!/usr/bin/env bash

SESSION_NAME="godot_dev"

# 1. Kill any existing session with this name to avoid overlapping binds
tmux kill-session -t "$SESSION_NAME" 2>/dev/null

# 2. Start a new detached session (creates Pane 0)
tmux new-session -d -s "$SESSION_NAME"

# 3. Create a vertical split (Creates Pane 1 on the Right)
tmux split-window -h -t "$SESSION_NAME:0"

# 4. Select the left pane (Pane 0) and split it horizontally (Creates Pane 2 on the Left Bottom)
tmux select-pane -t "$SESSION_NAME:0.0"
tmux split-window -v -t "$SESSION_NAME:0.0"

# --- Current Layout State Now Matches Your Target Arrangement ---
# Pane 0 = Left Upper (Client 1)
# Pane 1 = Left Lower (Client 2)
# Pane 2 = Right Side (Headless Server)

# 5. Send boot commands to each unique pane instance
tmux send-keys -t "$SESSION_NAME:0.2" "SERVER_MODE=1 godot --headless --path ." C-m
tmux send-keys -t "$SESSION_NAME:0.0" "godot --path . -- --client" C-m
tmux send-keys -t "$SESSION_NAME:0.1" "godot --path . -- --client" C-m

tmux attach-session -t "$SESSION_NAME"
