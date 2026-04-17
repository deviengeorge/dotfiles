#!/bin/bash
hyprctl dispatch workspace $1
hyprctl dispatch togglespecialworkspace __TEMP
hyprctl dispatch togglespecialworkspace __TEMP
